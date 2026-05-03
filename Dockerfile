# ============================================================
# STAGE 1: Build du module natif Rust
# ============================================================
FROM rust:1.77-slim-bookworm AS rust-builder

WORKDIR /app/native

RUN apt-get update && apt-get install -y \
pkg-config \
libssl-dev \
curl \
build-essential \
&& rm -rf /var/lib/apt/lists/*

COPY native/Cargo.toml ./
COPY native/build.rs ./

RUN mkdir -p src && \
echo 'fn main() {}' > src/main.rs && \
cargo build --release 2>/dev/null || true

COPY native/src ./src

RUN cargo build --release

# ============================================================
# STAGE 2: Build TypeScript
# ============================================================
FROM node:20-slim AS node-builder

WORKDIR /app

COPY package*.json ./
COPY tsconfig.json ./

RUN npm ci

COPY src ./src

RUN npm run build

# ============================================================
# STAGE 3: Image finale
# ============================================================
FROM node:20-slim AS production

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

COPY --from=node-builder /app/dist ./dist

COPY --from=rust-builder /app/native/target/release/libff_signals_native.so ./native/ 2>/dev/null || true
COPY --from=rust-builder /app/native/target/release/libff_signals_native.dylib ./native/ 2>/dev/null || true
COPY --from=rust-builder /app/native/target/release/ff_signals_native.dll ./native/ 2>/dev/null || true
COPY native/index.js ./native/

RUN mkdir -p /data

ENV NODE_ENV=production
ENV PORT=10000

EXPOSE 10000

CMD ["node", "dist/main.js"]