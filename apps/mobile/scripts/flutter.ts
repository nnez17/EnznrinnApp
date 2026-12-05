#!/usr/bin/env bun
// Resolves the Flutter SDK for Turbo tasks: FLUTTER_ROOT, then PATH.
import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";

const isWin = process.platform === "win32";
const exe = isWin ? "flutter.bat" : "flutter";
const root = process.env.FLUTTER_ROOT;

const candidates = [
  root && join(root, "bin", exe),
  root && join(root, exe),
  exe, // on PATH
].filter(Boolean);

const flutter = candidates.find((c) => c === exe || existsSync(c));

if (!flutter) {
  console.error(
    "Flutter SDK not found. Set FLUTTER_ROOT (e.g. FLUTTER_ROOT=D:/tools/sdk/flutter) " +
      "or add flutter to PATH.",
  );
  process.exit(1);
}

const result = spawnSync(flutter, process.argv.slice(2), {
  stdio: "inherit",
  shell: isWin,
});
process.exit(result.status ?? 1);
