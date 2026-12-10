# Documentation References

## Astro Image Optimization

### Using the Image Component for Remote Images
- Import `Image` from 'astro:assets' to use optimized images
- For remote images, configure authorized domains in astro.config.mjs using `image.domains`
- Always specify width and height to prevent Cumulative Layout Shift (CLS)
- Use format="webp" for better compression and performance
- The Image component automatically optimizes images at build time for prerendered pages

### Example Implementation
```astro
---
import { Image } from 'astro:assets';
const mediaUrl = import.meta.env.PUBLIC_MEDIA_URL;
---
<Image 
  src={`${mediaUrl}/images/featured.jpg`} 
  alt="Featured image" 
  width={1200}
  height={800}
  format="webp"
/>
```

### Configuration
```js
// astro.config.mjs
export default defineConfig({
  image: {
    domains: ['f004.backblazeb2.com'], // Allow optimization for Backblaze B2 bucket
  },
})
```

### Performance Optimizations for Photo Gallery
- Use `<Image>` component for thumbnails with lazy loading: `loading="lazy"`
- Set `format="webp"` for automatic format conversion (25-50% smaller files)
- For dynamic galleries with JavaScript, use regular `<img>` tags with preloading
- Add `<link rel="preload" as="image">` for first few images
- Implement JavaScript preloading for adjacent images during navigation

Source: Astro Docs - Images (https://docs.astro.build/en/guides/images/)

## Astro Components

### Component Structure
- Components have two parts: Component Script (between ---) and Component Template (HTML + JS expressions)
- Props are accessed via `Astro.props` in the frontmatter
- Components can accept children content via `<slot />` elements

### Creating Reusable Components
```astro
---
// Component Script - imports and props
import OtherComponent from './OtherComponent.astro';
const { propName } = Astro.props;
---
<!-- Component Template -->
<div>
  <slot /> <!-- Default slot for children -->
</div>
```

### Using Components
- Import components in the frontmatter
- Components must be capitalized when used
- Pass props as attributes
- Use `class:list` directive for dynamic classes

Source: Astro Docs - Components

## MDX Integration

### Installation and Setup
- Install with `npm install @astrojs/mdx`
- Add to astro.config.mjs: `import mdx from '@astrojs/mdx'` and `integrations: [mdx()]`
- MDX files use `.mdx` extension and support JSX expressions and components

### Key MDX Features
- Frontmatter support (YAML/TOML) works like standard Markdown
- Import and use Astro components and UI framework components
- Export variables and data using `export` statements
- Access frontmatter variables with `{frontmatter.variableName}`
- Components must include `client:` directives for interactivity

### Converting from Markdown
- Simply rename `.md` files to `.mdx`
- Existing frontmatter and content remain compatible
- MDX extends Markdown with component support

Source: Astro Docs - MDX Integration

## Font Setup with Fontsource

### Installing Fonts
- Install font packages via npm: `npm install @fontsource/[font-name]`
- Import specific weights to optimize loading: `@fontsource/inter/300.css`
- Import subset-specific CSS to avoid loading unnecessary language scripts: `@fontsource/inter/latin-400.css` (instead of `@fontsource/inter/400.css` which includes cyrillic, greek, vietnamese, etc.)
- Use in layouts for global application

### Implementation Pattern
- Create a BaseLayout component
- Import font in layout component script
- Apply font family in global CSS with system font fallbacks
- All pages using the layout automatically inherit the font

### Example Setup
```astro
---
// BaseLayout.astro
import '@fontsource/inter/latin-300.css';
---
<style is:global>
  html {
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
    font-weight: 300;
  }
</style>
```

Source: Astro Docs - Fonts Guide

## Dark Mode Implementation

### Theme Toggle Setup
- Add theme toggle button to navigation as regular menu item
- Use JavaScript to detect system preference and localStorage
- Toggle between "light" and "dark" text based on current theme
- Script handles theme persistence and system preference detection

### CSS Dark Mode Styling
- Use `html.dark` class to target dark mode styles
- Apply dark background (#0a0a0a) and light text (#ffffff) for dark mode
- Maintain monochrome color scheme with appropriate contrast
- Include smooth transitions for theme switching

### Implementation Pattern
```css
html {
  background-color: #ffffff;
  color: #000000;
}

html.dark {
  background-color: #0a0a0a;
  color: #ffffff;
}
```

Source: Astro Docs - Dark Mode Tutorial

## BaseLayout Full Viewport Mode

### Purpose
- Enables pages to use full viewport height without scrolling
- Uses CSS Grid for clean layout without hardcoded navbar heights
- Maintains consistent navigation across all pages

### Implementation
```astro
---
// In BaseLayout.astro
export interface Props {
  pageTitle?: string;
  fullViewport?: boolean;
}
const { pageTitle, fullViewport = false } = Astro.props;
---
<body class:list={[{ 'full-viewport': fullViewport }]}>
  <Navigation />
  <main class:list={[{ 'full-viewport': fullViewport }]}>
    <slot />
  </main>
</body>
```

### CSS for Full Viewport
```css
body.full-viewport {
  height: 100vh;
  height: 100dvh; /* visible height on phones; vh also counts the space under the browser toolbar */
  overflow: hidden;
  display: grid;
  grid-template-rows: auto 1fr;
}

main.full-viewport {
  padding: 0;
  max-width: none;
  overflow: hidden;
}
```

### Usage
```astro
<BaseLayout fullViewport={true}>
  <!-- Content that fills remaining viewport -->
</BaseLayout>
```

## HTML5 Video Poster Images

### Native Poster Attribute
- Use the native `poster` attribute on `<video>` elements for placeholder images
- The poster displays automatically while video is downloading/loading
- Browser handles showing/hiding the poster - no JavaScript or CSS transitions needed
- Poster automatically disappears when video starts playing or first frame is ready

### Optimizing Posters with Astro's getImage()
Use `getImage()` to convert remote poster images to WebP at build time:

```astro
---
import { getImage } from 'astro:assets';

const posterUrl = 'https://example.com/poster.png';
const optimizedPoster = await getImage({
  src: posterUrl,
  format: 'webp',
  width: 600,
  height: 800,
});
---

<video
  src={videoUrl}
  poster={optimizedPoster.src}
  preload="metadata"
  muted
  playsinline
></video>
```

### Key Benefits
- **Simple**: One attribute, browser handles all complexity
- **Standard**: HTML5 feature designed for this exact use case
- **Performant**: Browser optimizes poster display and transition
- **Build-time optimization**: getImage() converts to WebP during build
- **No JavaScript required**: No event listeners or transition logic needed

### Best Practices
- Use `getImage()` with `format: 'webp'` for ~25-50% smaller file sizes
- Specify width/height to match video dimensions
- Use `preload="metadata"` to load video metadata without full download
- Poster image should be first frame of video for seamless appearance
- Ensure remote image domains are configured in astro.config.mjs

Source: MDN Web Docs - HTML Video Element, Astro Docs - Images

## Mux Player (Web)

- Install: `npm install @mux/mux-player`, then `import '@mux/mux-player'` registers the `<mux-player>` web component
- Usage: `<mux-player playback-id="ID" metadata-video-title="Title"></mux-player>`
- Colors: `accent-color`, `primary-color` (icons), `secondary-color` (control bar background)
- Privacy: `disable-tracking` turns off Mux Data analytics entirely (`disable-cookies` only stops its cookies)
- Domain restriction: needs a signed playback ID plus a JWT (`playback_restriction_id` claim, passed as `playback-token`) that expires; restrictions are created via API only. Not practical for a static site.
- Aspect ratio: set with CSS, e.g. `style="aspect-ratio: 16 / 9; width: 100%"`
- Hide individual controls of the default theme with CSS vars set to `none`: `--seek-backward-button`, `--seek-forward-button`, `--playback-rate-button`, `--pip-button`, `--cast-button`, `--airplay-button` (also `--rendition-menu-button`, `--captions-button`, etc.). The `minimal` theme has no quality menu.
- Themes: `theme="minimal" | "microvideo" | "classic"`, each needs `import '@mux/mux-player/themes/<name>'`; built on Media Chrome, so custom themes are possible
- Poster: `poster="url"` or `thumbnail-time="seconds"`. Without either, the player uses image.mux.com/{PLAYBACK_ID}/thumbnail, which is the asset's default thumbnail: the middle of the video unless `thumbnail_time` is set on the asset (PATCH https://api.mux.com/video/v1/assets/{ASSET_ID} with `{"thumbnail_time": seconds}`; asset must be ready; applies to all playback IDs)
- CSS parts: style controls from outside with `mux-player::part(...)`, e.g. `::part(center play button)`; the large-screen pre-play button is `::part(center play button pre-play)`. Parts may need retesting after upgrades
- Note: Mux says Mux Player for Web is in maintenance mode (Video.js recommended for new projects)

Source: https://www.mux.com/docs/guides/mux-player-web, https://www.mux.com/docs/guides/set-a-default-thumbnail, https://www.mux.com/docs/guides/get-images-from-a-video, https://www.mux.com/docs/guides/player-customize-look-and-feel, https://www.mux.com/docs/guides/player-themes

## mdx-marimo (interactive marimo cells in MDX)

Source: https://marimo.io/blog/marimo-anywhere and https://github.com/marimo-team/mdx-marimo (docs/api)

### Setup (Astro)
- `npm install @marimo-team/mdx-marimo`. The package bundles `uv` (via `@manzt/uv`) so the build can run Python itself.
- Add the remark plugin to the MDX integration: `mdx({ remarkPlugins: [remarkMarimo] })` (import from `@marimo-team/mdx-marimo/remark`).
- In each MDX page that uses marimo, load the styles and browser runtime:
```mdx
import "@marimo-team/mdx-marimo/styles.css";
import marimoRuntimeUrl from "@marimo-team/mdx-marimo/element/auto?url";

<script type="module" src={marimoRuntimeUrl}></script>
```
- At build time the cells run once and their output is written into the HTML. In the browser, Pyodide hydrates them into one reactive notebook.

### Authoring
- All `python marimo` fences on a page share ONE notebook (dataflow across cells, MDX prose in between).
- Declare packages once per page with a `marimo-config` fence: `dependencies = ["numpy", "matplotlib"]`.
- `markdown marimo` fences render marimo Markdown (supports `$$...$$` LaTeX via KaTeX).
- Fence options: `echo=true` (show source), `output=false` (hide output), `editor=true` (reader-editable code; run with Ctrl/Cmd+Enter), `hide-code`, `eval=false`.
- A UI element's `.value` can't be read in the cell that defines it. Define sliders in one cell (`output=false`) and display and use them in another.

### Styling
- Theme follows the `dark` class on `<html>` automatically (`auto` mode).
- Override with `--marimo-island-*` CSS custom properties (background, foreground, accent, border, ...).

## Math in MDX (remark-math + rehype-katex)

- `astro.config.mjs` runs `remarkMath` before `remarkMarimo` and `rehypeKatex` as a rehype plugin, so `$...$` and `$$...$$` in MDX prose are typeset at build time. LaTeX braces are safe inside the dollars.
- A page that uses math imports the stylesheet once: `import "katex/dist/katex.min.css";`
- The `katex` dependency must stay on the same minor version that `rehype-katex` depends on (0.16.x). A newer stylesheet against older HTML renders superscripts and fractions at the wrong size.
- Outside math, MDX still treats `{` and `<` as JSX, so keep inequalities and set braces inside `$...$`.
