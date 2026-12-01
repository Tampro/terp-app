// Metro config: Expo's defaults (monorepo support included) + an explicit map for the @terp/* workspace packages.
// Seen 2026-12-01 on Windows: Metro sometimes failed with "Unable to resolve module @terp/ui" although the
// node_modules/@terp/* symlinks existed (random file, random run; Git Bash and PowerShell, with and without --clear).
// Root cause not found. Resolving @terp/<name> to packages/<name>/src/index.ts removes the dependency on the symlinks.
// Keep projectRoot / watchFolders / nodeModulesPaths at Expo's defaults (expo-doctor checks them).
const fs = require('node:fs');
const path = require('node:path');
const { getDefaultConfig } = require('expo/metro-config');

const config = getDefaultConfig(__dirname);

const packagesDir = path.resolve(__dirname, '../../packages');
const terpPackages = Object.fromEntries(
  fs
    .readdirSync(packagesDir, { withFileTypes: true })
    .filter((d) => d.isDirectory() && fs.existsSync(path.join(packagesDir, d.name, 'package.json')))
    .map((d) => [`@terp/${d.name}`, path.join(packagesDir, d.name, 'src', 'index.ts')]),
);

const defaultResolve = config.resolver.resolveRequest;
config.resolver.resolveRequest = (context, moduleName, platform) => {
  const filePath = terpPackages[moduleName];
  if (filePath) return { type: 'sourceFile', filePath };
  return (defaultResolve ?? context.resolveRequest)(context, moduleName, platform);
};

module.exports = config;
