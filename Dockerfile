FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates \
    && npm install -g pnpm@9.15.4
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --ignore-scripts
COPY . .
RUN pnpm run postinstall && pnpm build && chown -R node:node .next
ENV NODE_ENV=production
EXPOSE 3000
USER node
CMD ["sh", "-c", "pnpm db:migrate && exec node node_modules/next/dist/bin/next start -H 0.0.0.0 -p 3000"]
