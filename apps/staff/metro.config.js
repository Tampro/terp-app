// Metro config for an npm-workspaces app (Expo's default monorepo support + an explicit map for @terp/*).
// Seen 2026-12-01 on Windows: Metro sometimes fails with "Unable to resolve module @terp/ui" although the
// node_modules/@terp/* symlinks exist (random file, random run; from Git Bash and PowerShell, with and without --clear).
// Root cause not found. Mapping each workspace package to its real folder removes the dependency on the symlinks.
// Drive letters are upper-cased so every root has one spelling (jest needed that, see jest.workspace-config.js).
const fs = require('node:fs');
const path = require('node:path');
const { getDefaultConfig } = require('expo/metro-config');

const upperDrive = (p) => p.replace(/^[a-z]:/, (d) => d.toUpperCase());

const projectRoot = upperDrive(__dirname);
const workspaceRoot = upperDrive(path.resolve(projectRoot, '../..'));
const packagesDir = path.join(workspaceRoot, 'packages');

/** @terp/<name> → packages/<name> for every workspace package. */
const terpPackages = Object.fromEntries(
  fs
    .readdirSync(packagesDir, { withFileTypes: true })
    .filter((d) => d.isDirectory() && fs.existsSync(path.join(packagesDir, d.name, 'package.json')))
    .map((d) => [`@terp/${d.name}`, path.join(packagesDir, d.name)]),
);

const config = getDefaultConfig(projectRoot);
config.projectRoot = projectRoot;
config.watchFolders = [workspaceRoot];
config.resolver.nodeModulesPaths = [path.join(projectRoot, 'node_modules'), path.join(workspaceRoot, 'node_modules')];

const defaultResolve = config.resolver.resolveRequest;
config.resolver.resolveRequest = (context, moduleName, platform) => {
  const target = terpPackages[moduleName];
  if (target) return { type: 'sourceFile', filePath: path.join(target, 'src', 'index.ts') };
  return (defaultResolve ?? context.resolveRequest)(context, moduleName, platform);
};

module.exports = config;
