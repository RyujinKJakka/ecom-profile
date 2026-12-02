# Scaffold Astro 7 + Cloudflare + Tailwind 4 (NixOS)

Recette testée pour le storefront Vela Market, Phase 1 statique avec catalogue mock.

## Quand l'utiliser

Pour un nouveau scaffold Astro + Cloudflare du projet, ou pour diagnostiquer un build Astro/Cloudflare qui échoue
sur NixOS (workerd, scripts npm bloqués, tailwind 4).

## Versions de référence

| Paquet | Version testée |
| --- | --- |
| `astro` | 7.4.x |
| `@astrojs/cloudflare` | 14.4.x |
| `tailwindcss` / `@tailwindcss/vite` | 4.3.x |
| `typescript` | 6.0.x |
| `@astrojs/check` | 0.9.x |
| `wrangler` | 4.16x |
| `vitest` | 5.x |
| Node | 26 local, CI 22 LTS (Astro 7 exige >= 22.23.4) |
| npm | 12.x |

Vérifier les versions installées avec `npm ls --depth=0` plutôt que de copier ces numéros à l'aveugle.

## package.json

```json
{
  "name": "vela-market",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "astro dev",
    "build": "astro build",
    "preview": "astro preview",
    "serve:dist": "python3 -m http.server 4321 --bind 127.0.0.1 --directory dist/client",
    "lint": "eslint .",
    "typecheck": "astro check",
    "test": "vitest run"
  },
  "engines": { "node": ">=22.23.4" }
}
```

Astro 7 refuse les versions de Node 22 antérieures à 22.23.4 : ne pas écrire `>=22` dans `engines`, sinon un
environnement 22.0–22.22 passe la vérification puis échoue au build.

`serve:dist` sert le build statique sans `workerd` (utile sur NixOS) ; il suppose que `npm run build` a été lancé.

## Installation

```bash
npm install astro @astrojs/cloudflare tailwindcss @tailwindcss/vite
npm install -D typescript @astrojs/check wrangler vitest \
  eslint @eslint/js typescript-eslint eslint-plugin-astro globals
```

Si npm 12 signale des scripts d'installation bloqués :

```bash
npm install-scripts ls
npm install-scripts approve esbuild workerd
npm rebuild esbuild workerd
```

`esbuild` est nécessaire au build Vite. `workerd` est utilisé par le runtime local ; sur NixOS, le binaire npm
ne démarre pas, d'où la configuration `prerenderEnvironment: "node"` ci-dessous.

## astro.config.mjs

```js
import { defineConfig } from "astro/config";
import cloudflare from "@astrojs/cloudflare";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  site: "https://vela-market.example",
  output: "static",
  adapter: cloudflare({
    // NixOS ne peut pas exécuter le binaire workerd fourni par npm.
    // Le prérendu statique utilise donc Node ; Cloudflare reste la cible de déploiement.
    prerenderEnvironment: "node",
  }),
  vite: { plugins: [tailwindcss()] },
});
```

Avec Astro 7, `output: "static"` accepte l'adaptateur et produit un site prérendu. Ne pas confondre avec un
build Worker SSR : la sortie statique ne contient pas de `_worker.js`.

## tsconfig.json

```json
{
  "extends": "astro/tsconfigs/strict",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": [".astro/types.d.ts", "**/*"],
  "exclude": ["dist"]
}
```

Avec TypeScript 6, `baseUrl` est déprécié et un `npx tsc -p tsconfig.json` brut peut échouer (TS5101) alors que
`astro check` passe. La commande de référence du projet est `npm run typecheck` (`astro check`) ; ne pas conclure
que le scaffold est cassé sur ce seul symptôme.

## eslint.config.js (flat config)

```js
import js from "@eslint/js";
import tseslint from "typescript-eslint";
import astro from "eslint-plugin-astro";
import globals from "globals";

export default tseslint.config(
  { ignores: ["dist/**", ".astro/**", "node_modules/**", ".wrangler/**"] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  ...astro.configs.recommended,
  {
    languageOptions: {
      globals: { ...globals.browser, ...globals.node },
    },
    rules: {
      "no-unused-vars": "off",
      "@typescript-eslint/no-unused-vars": ["warn", { argsIgnorePattern: "^_" }],
    },
  },
);
```

`tseslint.config` peut émettre un hint de dépréciation ; ce n'est pas une erreur de lint. Ne pas ajouter de
plugin ou de dépendance sans nécessité.

## Tailwind 4

`src/styles/global.css` :

```css
@import "tailwindcss";

@theme {
  --font-sans: "Inter", ui-sans-serif, system-ui, sans-serif;
  --color-ink-950: #071521;
  --color-teal-600: #0f766e;
  --color-sand-50: #fbf8f3;
  --color-coral-500: #e85d4a;
}

@layer base {
  body {
    background-color: var(--color-sand-50);
    color: var(--color-ink-950);
    font-family: var(--font-sans);
  }
}
```

Les classes générées (`bg-ink-950`, `text-teal-600`) existent après `@theme`. Pour des couleurs calculées ou
venant de données JSON, utiliser des variables CSS inline (`style="--tile-from:…"`) plutôt que de concaténer des
noms de classes que Tailwind ne peut pas voir au build.

## Validation

```bash
npm run lint
npm run typecheck
npm run build
find dist -maxdepth 2 -type f | head
```

Sortie observée avec l'adaptateur en mode statique :

```text
dist/client/index.html
dist/client/_headers
dist/client/wrangler.json
```

Lire ce `wrangler.json` généré avant d'écrire un `wrangler.jsonc` à la racine pour le déploiement.

## wrangler.jsonc pour un build statique

Config testée à la racine, après `npm run build` :

```jsonc
{
  "$schema": "node_modules/wrangler/config-schema.json",
  "name": "vela-market",
  "compatibility_date": "2026-11-17",
  "observability": { "enabled": true },
  "assets": { "directory": "./dist/client" },
  "vars": {
    "CATALOG_SOURCE": "mock",
    "PUBLIC_SITE_NAME": "Vela Market"
  }
}
```

`npx wrangler deploy --dry-run --outdir=.wrangler/dry-run` doit lire `dist/client` et sortir avec le code 0.
Wrangler peut afficher « Using redirected Wrangler configuration » et utiliser le `dist/client/wrangler.json`
généré par l'adaptateur : c'est normal. Vérifier les bindings et le nombre de fichiers, pas seulement le code de
sortie. Supprimer les éventuels harnais `dist/client/qa-seed-*.html` avant le dry-run final.

## Pièges

- **`Error: write EPIPE` dans miniflare/workerd au build** : le prérendu tente d'utiliser le binaire `workerd`
  npm, incompatible avec NixOS. `cloudflare({ prerenderEnvironment: "node" })` corrige le build statique.
- **Scripts npm bloqués** : approuver uniquement `esbuild` et `workerd`, puis `npm rebuild` ; ne pas utiliser
  `--ignore-scripts` comme solution permanente, sinon le build échoue silencieusement.
- **`npm create astro` dans un dépôt existant** : le scaffolder interactif peut écraser `docs/` ou `README.md`.
  Écrire les fichiers de config manuellement et installer les paquets.
- **Tailwind 3 vs 4** : `@astrojs/tailwind` et `tailwind.config.js` ne sont pas la voie Tailwind 4 ; utiliser
  `@tailwindcss/vite` et `@import "tailwindcss"`.
- **`getStaticPaths` hissé hors du composant** : il ne peut pas référencer une constante déclarée dans le
  frontmatter (`SLUGS`, `LEGAL_PAGES`). Le build échoue avec `X is not defined` dans un chunk `_slug_`. Utiliser
  une liste littérale dans `getStaticPaths`, ou importer les données d'un module `.ts` séparé ; récupérer ensuite
  la page dans le composant via `Astro.params.slug`.
- **Narrowing perdu dans les fonctions imbriquées** : `if (panel && grid) { function apply() { grid.hidden = … } }`
  donne `ts(18047): 'grid' is possibly 'null'`. Aliaser dans le guard (`const productGrid = grid`) et utiliser
  l'alias dans les closures.
- **SSR plus tard** : ne pas copier une config Worker trouvée en ligne. Changer `output`, rebuild, inspecter la
  sortie réelle, puis écrire `wrangler.jsonc`. Le scaffold actuel est volontairement statique.
