# Étape 1 : Compilation avec LDC et DUB sur Ubuntu 24.04
FROM ubuntu:24.04 AS builder

# Installation de LDC, DUB et de toutes les dépendances système (incluant unixodbc-dev)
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
COPY . .


RUN dub build --build=release --compiler=ldc2


# Étape 2 : Image finale légère pour l'exécution
FROM ubuntu:24.04

# Ajout des bibliothèques d'exécution requises par le programme D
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

# Copie de l'exécutable "webd" et des dossiers statiques/templates
COPY --from=builder /app/webd /app/webd
#COPY --from=builder /app/public /app/public
COPY --from=builder /app/views /app/views

EXPOSE 8080

CMD ["./webd"]
