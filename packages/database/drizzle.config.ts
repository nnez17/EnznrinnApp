import { config } from "dotenv";
import { defineConfig } from "drizzle-kit";

// Monorepo root .env (Neon pooled connection string); falls back to the
// process environment so CI can inject DATABASE_URL directly.
config({ path: "../../.env" });

export default defineConfig({
  schema: "./schema/index.ts",
  out: "./migrations",
  dialect: "postgresql",
  dbCredentials: { url: process.env.DATABASE_URL! },
});
