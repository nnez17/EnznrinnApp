#!/usr/bin/env bun
// Resolves the Flutter SDK for Turbo tasks: FLUTTER_ROOT (env or root .env), then PATH.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

const env: Record<string, string | undefined> = { ...process.env };
const rootEnvPath = resolve(import.meta.dir, "../../../.env");
if (existsSync(rootEnvPath)) {
  for (const rawLine of readFileSync(rootEnvPath, "utf8").split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#")) continue;
    const eq = line.indexOf("=");
    if (eq <= 0) continue;
    const key = line.slice(0, eq).trim();
    const val = line.slice(eq + 1).trim().replace(/^["']|["']$/g, "");
    if (!env[key] && val) env[key] = val;
  }
}

const isWin = process.platform === "win32";
const exe = isWin ? "flutter.bat" : "flutter";
const root = env.FLUTTER_ROOT;

const candidates = [
  root && join(root, "bin", exe),
  root && join(root, exe),
  Bun.which(exe),
].filter((c): c is string => Boolean(c));

const flutter = candidates.find((c) => existsSync(c));

if (!flutter) {
  console.error(
    "Flutter SDK not found. Set FLUTTER_ROOT in .env (e.g. FLUTTER_ROOT=D:/tools/sdk/flutter) " +
      "or add flutter to PATH.",
  );
  process.exit(1);
}

const args = process.argv.slice(2);
const subcmd = args[0];
const hasApiDefine = args.some((a) => a.startsWith("--dart-define=API_URL="));
if ((subcmd === "run" || subcmd === "build") && env.API_URL && !hasApiDefine) {
  args.push(`--dart-define=API_URL=${env.API_URL}`);
}

const result = spawnSync(flutter, args, {
  stdio: "inherit",
  shell: isWin,
  env,
});
process.exit(result.status ?? 1);
