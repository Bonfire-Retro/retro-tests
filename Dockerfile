FROM mcr.microsoft.com/playwright:v1.60.0-noble
WORKDIR /tests
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0
RUN corepack enable
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile
COPY playwright.config.ts tsconfig.json .env ./
COPY tests/ tests/
ENTRYPOINT ["./node_modules/.bin/playwright", "test"]
