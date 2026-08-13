import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import svgr from 'vite-plugin-svgr';

const port = Number(process.env.WEB_PORT) || 3000;

export default defineConfig({
  plugins: [react(), svgr()],
  // GitLab Pages publishes whatever lands in public/, and public/ is already
  // taken by Vite's static-asset dir, so the CI job renames dist/ after build.
  build: { outDir: 'dist' },
  server: { port, host: true },
  preview: { port, host: true },
});
