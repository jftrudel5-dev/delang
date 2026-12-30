# Étape 1 : Compilation avec LDC et DUB sur Ubuntu 24.04
FROM ubuntu:24.04 AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    ldc \
    dub \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    libsqlite3-dev \
    libpq-dev \
    libevent-dev \
    unixodbc-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 1. Copier uniquement les fichiers de dépendances DUB
COPY dub.json dub.selections.json* ./

# 2. Pré-compiler toutes les dépendances (vibe-d, etc.) via un fichier factice
# Cette étape sera mise en cache tant que dub.json ne change pas
RUN mkdir -p source && \
    echo "void main() {}" > source/app.d && \
    dub build --build=release --compiler=ldc2 && \
    rm -rf source

# 3. Copier le vrai code source et les vues (seule cette partie tournera à chaque modif)
COPY source ./source
COPY views ./views
# Décommentez si vous avez un dossier public :
# COPY public ./public

# 4. Compiler uniquement votre application (les dépendances sont déjà compilées)
RUN dub build --build=release --compiler=ldc2


# Étape 2 : Image finale légère pour l'exécution
FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    libphobos2-ldc-shared106 \
    libssl3 \
    libevent-2.1-7t64 \
    libsqlite3-0 \
    libpq5 \
    unixodbc \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=builder /app/webd /app/webd
#COPY --from=builder /app/public /app/public
COPY --from=builder /app/views /app/views

EXPOSE 8080

CMD ["./webd"]

