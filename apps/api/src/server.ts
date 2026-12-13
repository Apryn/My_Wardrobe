import 'dotenv/config';
import { loadConfig } from './config/env.js';
import { buildApp } from './app.js';

async function start(): Promise<void> {
  const config = loadConfig();
  const { app } = await buildApp({ config });

  const shutdown = async (signal: string) => {
    app.log.info({ signal }, 'Shutting down My Wardrobe API');
    await app.close();
    process.exit(0);
  };

  process.on('SIGINT', () => void shutdown('SIGINT'));
  process.on('SIGTERM', () => void shutdown('SIGTERM'));

  await app.listen({
    host: config.API_HOST,
    port: config.API_PORT,
  });

  app.log.info(
    { host: config.API_HOST, port: config.API_PORT, env: config.APP_ENV },
    'My Wardrobe API listening',
  );
}

start().catch((err) => {
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
});
