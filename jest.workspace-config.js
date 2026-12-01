// Shared jest config for every workspace (apps/*, packages/*).
// Windows: when the shell's cwd starts with a lowercase drive ("c:\…", as VS Code opens it), jest resolves the
// symlinked @terp/* packages under "c:\…" while node_modules resolve under "C:\…". Jest's module registry is case
// sensitive, so React gets loaded twice and every hook in a package component fails ("reading 'useContext'" of null).
// Mapping @terp/* to an upper-case-drive path keeps one React.
const path = require('node:path');

const root = path.resolve(__dirname).replace(/^[a-z]:/, (d) => d.toUpperCase());

module.exports = {
  preset: 'jest-expo',
  // Screen tests render a full tree; with every file in parallel (and on CI runners) 5 s was too tight (seen 2026-12-01).
  testTimeout: 15000,
  moduleNameMapper: {
    '^@terp/([^/]+)$': path.join(root, 'packages', '$1', 'src', 'index.ts'),
  },
};
