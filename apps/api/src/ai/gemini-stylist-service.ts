import { randomUUID } from 'node:crypto';
import { GoogleGenAI } from '@google/genai';
import type {
  AiChatRequest,
  AiOutfitSuggestion,
  AiRecommendationRequest,
  AiStylistResponse,
} from '@my-wardrobe/api-contracts';
import type { AppConfig } from '../config/env.js';
import { AppError } from '../errors/app-error.js';
import type { ClothingItemEntity, WardrobeService } from '../wardrobe/wardrobe-service.js';
import { InMemoryAiStylistRepository, type AiStylistRepository } from './ai-repository.js';

export interface AiChatMessageEntity {
  id: string;
  userId: string;
  sessionId: string;
  role: 'user' | 'assistant';
  content: string;
  recommendedItemIds: string[];
  source: 'gemini' | 'fallback';
  createdAt: string;
}

export interface AiUsageLogEntity {
  id: string;
  userId: string;
  endpoint: string;
  model: string;
  promptTokens: number;
  outputTokens: number;
  estimatedCostUsd: number;
  status: 'pending' | 'ok' | 'fallback' | 'rate_limited' | 'error';
  latencyMs: number;
  createdAt: string;
}

export interface GeminiClientAdapter {
  generateStylistJson(params: {
    model: string;
    systemInstruction: string;
    prompt: string;
    timeoutMs: number;
  }): Promise<{ text: string; promptTokens: number; outputTokens: number }>;
}

const STYLIST_RESPONSE_SCHEMA = {
  type: 'object',
  properties: {
    summary: { type: 'string' },
    limitations: { type: 'string' },
    suggestions: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          title: { type: 'string' },
          itemIds: { type: 'array', items: { type: 'string' } },
          reasoning: { type: 'string' },
          colorHarmonyNotes: { type: 'string' },
        },
        required: ['title', 'itemIds', 'reasoning', 'colorHarmonyNotes'],
      },
    },
  },
  required: ['summary', 'suggestions'],
};

export class OfficialGeminiClientAdapter implements GeminiClientAdapter {
  private readonly client: GoogleGenAI;

  constructor(apiKey: string) {
    this.client = new GoogleGenAI({ apiKey });
  }

  async generateStylistJson(params: {
    model: string;
    systemInstruction: string;
    prompt: string;
    timeoutMs: number;
  }): Promise<{ text: string; promptTokens: number; outputTokens: number }> {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), params.timeoutMs);

    try {
      const interaction = await this.client.interactions.create(
        {
          model: params.model,
          system_instruction: params.systemInstruction,
          input: params.prompt,
          store: false,
          response_format: {
            type: 'text',
            mime_type: 'application/json',
            schema: STYLIST_RESPONSE_SCHEMA,
          },
        },
        { signal: controller.signal },
      );

      const text = interaction.output_text ?? '';
      const promptTokens = Math.ceil((params.systemInstruction.length + params.prompt.length) / 4);
      const outputTokens = Math.ceil(text.length / 4);
      return { text, promptTokens, outputTokens };
    } finally {
      clearTimeout(timer);
    }
  }
}

const SYSTEM_PROMPT = [
  'You are the My Wardrobe AI Stylist.',
  'STRICT RULES:',
  '1. Recommend ONLY items present in the provided JSON wardrobe inventory using their exact UUID `id`.',
  '2. NEVER invent, hallucinate, or claim the user owns items outside the provided inventory.',
  '3. If the inventory lacks items needed for the requested occasion, weather, or location, explain the gap clearly in `limitations`.',
  '4. Prioritize color harmony, location availability, and least-worn items when requested.',
  '5. Respond strictly in JSON matching the response schema.',
].join('\n');

export class GeminiStylistService {
  private readonly adapter: GeminiClientAdapter | null;
  private readonly repository: AiStylistRepository;

  constructor(
    private readonly config: Pick<
      AppConfig,
      'GEMINI_API_KEY' | 'GEMINI_MODEL' | 'AI_DAILY_LIMIT_PER_USER' | 'AI_TIMEOUT_MS'
    >,
    private readonly wardrobeService: WardrobeService,
    private readonly checkPreferences: (userId: string) => Promise<{
      aiEnabled: boolean;
      aiSendPhotoConsent: boolean;
    }>,
    adapter?: GeminiClientAdapter | null,
    repository?: AiStylistRepository,
    private readonly onFallbackWarning?: (details: { endpoint: string; reason: string }) => void,
  ) {
    this.repository = repository ?? new InMemoryAiStylistRepository();
    if (adapter !== undefined) {
      this.adapter = adapter;
    } else if (config.GEMINI_API_KEY && config.GEMINI_API_KEY.trim().length > 0) {
      this.adapter = new OfficialGeminiClientAdapter(config.GEMINI_API_KEY.trim());
    } else {
      this.adapter = null;
    }
  }

  async getDailyUsage(userId: string): Promise<{
    dailyUsed: number;
    dailyLimit: number;
    estimatedCostUsd: number;
  }> {
    const startOfDay = new Date();
    startOfDay.setUTCHours(0, 0, 0, 0);
    const summary = await this.repository.getDailyUsageSummary(userId, startOfDay.toISOString());
    return {
      dailyUsed: summary.count,
      dailyLimit: this.config.AI_DAILY_LIMIT_PER_USER,
      estimatedCostUsd: summary.estimatedCostUsd,
    };
  }

  private async reserveQuotaAndVerifyConsent(
    userId: string,
    endpoint: string,
    includePhotos: boolean,
  ): Promise<string> {
    const prefs = await this.checkPreferences(userId);
    if (!prefs.aiEnabled) {
      throw AppError.forbidden('AI Stylist is disabled in user preferences');
    }
    if (includePhotos && !prefs.aiSendPhotoConsent) {
      throw AppError.forbidden(
        'Explicit photo AI consent is required before sending wardrobe images to AI',
      );
    }
    const startOfDay = new Date();
    startOfDay.setUTCHours(0, 0, 0, 0);
    const usageLogId = randomUUID();
    const reservation = await this.repository.reserveDailyQuotaSlot({
      id: usageLogId,
      userId,
      endpoint,
      model: this.config.GEMINI_MODEL,
      sinceIso: startOfDay.toISOString(),
      dailyLimit: this.config.AI_DAILY_LIMIT_PER_USER,
      createdAt: new Date().toISOString(),
    });
    if (!reservation.reserved) {
      throw new AppError({
        statusCode: 429,
        code: 'RATE_LIMITED',
        message: `Daily AI Stylist quota (${this.config.AI_DAILY_LIMIT_PER_USER}) reached`,
      });
    }
    return usageLogId;
  }

  private async buildGroundedInventory(userId: string, locationId?: string) {
    const [items, categoryList, colorList, locationList] = await Promise.all([
      this.wardrobeService.listItems(userId, { locationId, status: 'available' }),
      this.wardrobeService.listCategories(userId),
      this.wardrobeService.listColors(userId),
      this.wardrobeService.listLocations(userId),
    ]);

    const categories = new Map(categoryList.map((c) => [c.id, c.name]));
    const colors = new Map(colorList.map((c) => [c.id, { name: c.name, hex: c.hexCode }]));
    const locations = new Map(locationList.map((l) => [l.id, l.name]));

    const inventory = items.map((item) => ({
      id: item.id,
      name: item.name,
      category: item.categoryId ? (categories.get(item.categoryId) ?? 'Lainnya') : 'Lainnya',
      color: item.primaryColorId ? (colors.get(item.primaryColorId)?.name ?? 'Netral') : 'Netral',
      colorHex: item.primaryColorId ? (colors.get(item.primaryColorId)?.hex ?? null) : null,
      location: item.locationId ? (locations.get(item.locationId) ?? 'Unspecified') : 'Unspecified',
      wearCount: item.wearCount,
      isFavorite: item.isFavorite,
    }));

    return { items, inventory, validIds: new Set(items.map((i) => i.id)) };
  }

  private buildDeterministicFallback(params: {
    items: ClothingItemEntity[];
    inventory: Array<{
      id: string;
      name: string;
      category: string;
      color: string;
      location: string;
      wearCount: number;
    }>;
    preferLeastWorn: boolean;
    occasion?: string;
    activity?: string;
    weather?: string;
    colorPreference?: string;
    reasonNote?: string;
  }): { summary: string; limitations: string | null; suggestions: AiOutfitSuggestion[] } {
    if (params.inventory.length === 0) {
      return {
        summary:
          'Belum ada pakaian tersedia untuk direkomendasikan pada kriteria lokasi/status ini.',
        limitations:
          'Lemari tidak memiliki pakaian berstatus available pada filter yang dipilih. Tambahkan pakaian terlebih dahulu agar AI Stylist dapat menyusun rekomendasi nyata.',
        suggestions: [],
      };
    }

    const sorted = [...params.inventory].sort((a, b) => {
      if (params.preferLeastWorn) {
        return a.wearCount - b.wearCount || a.name.localeCompare(b.name);
      }
      if (params.colorPreference) {
        const pref = params.colorPreference.toLowerCase();
        const aMatch = a.color.toLowerCase().includes(pref) ? 0 : 1;
        const bMatch = b.color.toLowerCase().includes(pref) ? 0 : 1;
        if (aMatch !== bMatch) return aMatch - bMatch;
      }
      return a.wearCount - b.wearCount;
    });

    const picked = sorted.slice(0, Math.min(3, sorted.length));
    const names = picked.map((p) => `${p.name} (${p.color})`).join(', ');
    const contextParts = [
      params.occasion ? `acara ${params.occasion}` : null,
      params.activity ? `aktivitas ${params.activity}` : null,
      params.weather ? `cuaca ${params.weather}` : null,
    ].filter(Boolean);

    const limitations =
      picked.length < 2
        ? 'Koleksi yang tersedia masih terbatas (< 2 item); tambahkan atasan, bawahan, atau alas kaki untuk kombinasi lebih lengkap.'
        : (params.reasonNote ?? null);

    return {
      summary:
        contextParts.length > 0
          ? `Rekomendasi dari koleksi nyata Anda untuk ${contextParts.join(', ')}: ${names}.`
          : `Rekomendasi dari koleksi nyata Anda: ${names}.`,
      limitations,
      suggestions: [
        {
          title: params.preferLeastWorn
            ? 'Kombinasi Item Jarang Dipakai'
            : `Kombinasi ${params.occasion ?? 'Harian Minimalis'}`,
          itemIds: picked.map((p) => p.id),
          reasoning: `Dipilih hanya dari ${params.inventory.length} item yang benar-benar tersedia di lemari Anda (${picked.map((p) => `${p.name} di ${p.location}`).join('; ')}).`,
          colorHarmonyNotes: `Palet warna terkoordinasi: ${[...new Set(picked.map((p) => p.color))].join(' + ')}.`,
        },
      ],
    };
  }

  private sanitizeSuggestions(
    suggestions: AiOutfitSuggestion[],
    validIds: Set<string>,
  ): { cleaned: AiOutfitSuggestion[]; strippedCount: number } {
    let strippedCount = 0;
    const cleaned: AiOutfitSuggestion[] = [];
    for (const s of suggestions) {
      const validItemIds = s.itemIds.filter((id) => {
        const ok = validIds.has(id);
        if (!ok) strippedCount += 1;
        return ok;
      });
      if (validItemIds.length > 0) {
        cleaned.push({ ...s, itemIds: validItemIds });
      }
    }
    return { cleaned, strippedCount };
  }

  async recommend(userId: string, request: AiRecommendationRequest): Promise<AiStylistResponse> {
    const usageLogId = await this.reserveQuotaAndVerifyConsent(
      userId,
      '/v1/ai/recommend',
      request.includePhotos,
    );
    const start = performance.now();
    const { items, inventory, validIds } = await this.buildGroundedInventory(
      userId,
      request.locationId,
    );

    const prompt = JSON.stringify({
      task: 'recommend_outfit',
      criteria: {
        occasion: request.occasion ?? null,
        activity: request.activity ?? null,
        weather: request.weather ?? null,
        preferLeastWorn: request.preferLeastWorn,
        colorPreference: request.colorPreference ?? null,
      },
      wardrobeInventory: inventory,
    });

    return this.executeWithFallback({
      usageLogId,
      userId,
      endpoint: '/v1/ai/recommend',
      prompt,
      items,
      inventory,
      validIds,
      startMs: start,
      fallbackParams: {
        preferLeastWorn: request.preferLeastWorn,
        occasion: request.occasion,
        activity: request.activity,
        weather: request.weather,
        colorPreference: request.colorPreference,
      },
    });
  }

  async chat(userId: string, request: AiChatRequest): Promise<AiStylistResponse> {
    const usageLogId = await this.reserveQuotaAndVerifyConsent(
      userId,
      '/v1/ai/chat',
      request.includePhotos,
    );
    const start = performance.now();
    const { items, inventory, validIds } = await this.buildGroundedInventory(
      userId,
      request.locationId,
    );

    const now = new Date().toISOString();
    await this.repository.appendChatMessage({
      id: randomUUID(),
      userId,
      sessionId: request.sessionId,
      role: 'user',
      content: request.message,
      recommendedItemIds: [],
      source: 'gemini',
      createdAt: now,
    });

    const prompt = JSON.stringify({
      task: 'stylist_chat',
      userMessage: request.message,
      weather: request.weather ?? null,
      wardrobeInventory: inventory,
    });

    const response = await this.executeWithFallback({
      usageLogId,
      userId,
      endpoint: '/v1/ai/chat',
      prompt,
      items,
      inventory,
      validIds,
      startMs: start,
      fallbackParams: {
        preferLeastWorn: request.message.toLowerCase().includes('jarang'),
        occasion: request.message,
        weather: request.weather,
      },
    });

    await this.repository.appendChatMessage({
      id: randomUUID(),
      userId,
      sessionId: request.sessionId,
      role: 'assistant',
      content: response.summary,
      recommendedItemIds: response.suggestions.flatMap((s) => s.itemIds),
      source: response.source,
      createdAt: new Date().toISOString(),
    });

    return response;
  }

  async listChatHistory(userId: string, sessionId = 'default'): Promise<AiChatMessageEntity[]> {
    return this.repository.listChatMessages(userId, sessionId);
  }

  private async executeWithFallback(params: {
    usageLogId: string;
    userId: string;
    endpoint: string;
    prompt: string;
    items: ClothingItemEntity[];
    inventory: Array<{
      id: string;
      name: string;
      category: string;
      color: string;
      location: string;
      wearCount: number;
    }>;
    validIds: Set<string>;
    startMs: number;
    fallbackParams: {
      preferLeastWorn: boolean;
      occasion?: string;
      activity?: string;
      weather?: string;
      colorPreference?: string;
    };
  }): Promise<AiStylistResponse> {
    if (this.adapter && params.inventory.length > 0) {
      try {
        const res = await this.adapter.generateStylistJson({
          model: this.config.GEMINI_MODEL,
          systemInstruction: SYSTEM_PROMPT,
          prompt: params.prompt,
          timeoutMs: this.config.AI_TIMEOUT_MS,
        });

        const parsed = JSON.parse(res.text) as {
          summary?: string;
          limitations?: string | null;
          suggestions?: AiOutfitSuggestion[];
        };
        const { cleaned, strippedCount } = this.sanitizeSuggestions(
          Array.isArray(parsed.suggestions) ? parsed.suggestions : [],
          params.validIds,
        );

        const estimatedCostUsd = Number(
          ((res.promptTokens * 0.00025 + res.outputTokens * 0.001) / 1000).toFixed(6),
        );
        await this.repository.finalizeUsageLog({
          id: params.usageLogId,
          model: this.config.GEMINI_MODEL,
          promptTokens: res.promptTokens,
          outputTokens: res.outputTokens,
          estimatedCostUsd,
          status: 'ok',
          latencyMs: Math.round(performance.now() - params.startMs),
        });

        const limitations =
          strippedCount > 0
            ? `${parsed.limitations ? `${parsed.limitations} ` : ''}(${strippedCount} item non-koleksi disaring otomatis agar hanya menampilkan pakaian yang Anda miliki.)`
            : (parsed.limitations ?? null);

        return {
          source: 'gemini',
          model: this.config.GEMINI_MODEL,
          summary: parsed.summary ?? 'Rekomendasi outfit berdasarkan koleksi lemari Anda.',
          limitations,
          suggestions: cleaned,
          usage: await this.getDailyUsage(params.userId),
        };
      } catch (err) {
        this.onFallbackWarning?.({
          endpoint: params.endpoint,
          reason: err instanceof Error ? err.name : 'unknown_error',
        });
      }
    }

    const fallback = this.buildDeterministicFallback({
      items: params.items,
      inventory: params.inventory,
      ...params.fallbackParams,
      reasonNote: this.adapter
        ? 'Gemini sedang tidak tersedia/timeout; menampilkan rekomendasi lokal tervalidasi dari koleksi nyata Anda.'
        : 'GEMINI_API_KEY belum dikonfigurasi; menampilkan mode fallback tervalidasi dari koleksi nyata Anda.',
    });

    await this.repository.finalizeUsageLog({
      id: params.usageLogId,
      model: 'wardrobe-deterministic-fallback',
      promptTokens: 0,
      outputTokens: 0,
      estimatedCostUsd: 0,
      status: 'fallback',
      latencyMs: Math.round(performance.now() - params.startMs),
    });

    return {
      source: 'fallback',
      model: 'wardrobe-deterministic-fallback',
      summary: fallback.summary,
      limitations: fallback.limitations,
      suggestions: fallback.suggestions,
      usage: await this.getDailyUsage(params.userId),
    };
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.repository.purgeUserData(userId);
  }
}
