// @ts-check
import { defineConfig } from 'astro/config';
import mdx from '@astrojs/mdx';
import { remarkMarimo } from '@marimo-team/mdx-marimo/remark';
import remarkMath from 'remark-math';
import rehypeKatex from 'rehype-katex';

export default defineConfig({
  site: 'https://ethanmaccumber.com',
  trailingSlash: 'always',
  image: {
    domains: ['f004.backblazeb2.com'],
  },
  integrations: [mdx({ remarkPlugins: [remarkMath, remarkMarimo], rehypePlugins: [rehypeKatex] })],
})
