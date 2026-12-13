import { OAuth2Client } from 'google-auth-library';
import { AppError } from '../errors/app-error.js';

export interface VerifiedGoogleIdentity {
  subject: string;
  email: string;
  emailVerified: boolean;
  displayName: string | null;
  avatarUrl: string | null;
  audience: string;
  issuer: string;
  expiresAtSeconds: number;
}

export interface GoogleTokenVerifier {
  verifyIdToken(idToken: string): Promise<VerifiedGoogleIdentity>;
}

const VALID_GOOGLE_ISSUERS = new Set(['accounts.google.com', 'https://accounts.google.com']);

export class OidcGoogleTokenVerifier implements GoogleTokenVerifier {
  private readonly client: OAuth2Client;
  private readonly allowedAudiences: readonly string[];

  constructor(allowedAudiences: readonly string[], client?: OAuth2Client) {
    if (allowedAudiences.length === 0) {
      throw new Error('At least one allowed Google OAuth audience is required');
    }
    this.allowedAudiences = [...allowedAudiences];
    this.client = client ?? new OAuth2Client();
  }

  async verifyIdToken(idToken: string): Promise<VerifiedGoogleIdentity> {
    if (!idToken || idToken.trim().length < 20) {
      throw AppError.unauthorized('Malformed Google ID token');
    }

    let payload;
    try {
      const ticket = await this.client.verifyIdToken({
        idToken,
        audience: [...this.allowedAudiences],
      });
      payload = ticket.getPayload();
    } catch {
      throw AppError.unauthorized('Invalid or expired Google ID token');
    }

    if (!payload) {
      throw AppError.unauthorized('Google ID token payload is missing');
    }

    const { sub, email, email_verified, name, picture, aud, iss, exp } = payload;

    if (!iss || !VALID_GOOGLE_ISSUERS.has(iss)) {
      throw AppError.unauthorized('Google ID token issuer is not trusted');
    }

    if (!aud || !this.allowedAudiences.includes(aud)) {
      throw AppError.unauthorized('Google ID token audience is not allowed');
    }

    const nowSeconds = Math.floor(Date.now() / 1000);
    if (!exp || exp <= nowSeconds) {
      throw AppError.unauthorized('Google ID token has expired');
    }

    if (!sub || !email) {
      throw AppError.unauthorized('Google ID token is missing required identity claims');
    }

    if (!email_verified) {
      throw AppError.forbidden('Google account email must be verified');
    }

    return {
      subject: sub,
      email,
      emailVerified: Boolean(email_verified),
      displayName: name ?? null,
      avatarUrl: picture ?? null,
      audience: aud,
      issuer: iss,
      expiresAtSeconds: exp,
    };
  }
}
