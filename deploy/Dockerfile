FROM python:3.14-slim

# Le conteneur est le seul centre de gestion : il doit pouvoir builder,
# tester, committer et deployer le site Astro/Cloudflare sans dependre de l'hote.
ARG NODE_VERSION=24.23.0

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      curl \
      git \
      gnupg \
      jq \
      less \
      libatomic1 \
      libgomp1 \
      openssh-client \
      passwd \
      procps \
      ripgrep \
      rsync \
      xz-utils \
 && rm -rf /var/lib/apt/lists/*

# UID/GID de l'hote (1000:100) : necessaire pour les volumes partages,
# les permissions des fichiers et le client SSH (getpwuid).
RUN (getent group 100 >/dev/null || groupadd --gid 100 users) \
 && (getent passwd 1000 >/dev/null || useradd --uid 1000 --gid 100 \
      --home-dir /home/hermes --shell /bin/bash --no-create-home hermes)

# Node 22 (Astro 7 exige >= 22). Tarball officiel pour une version deterministe.
RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" -o /tmp/node.tar.xz \
 && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 \
 && rm -f /tmp/node.tar.xz \
 && node --version \
 && npm --version

# GitHub CLI : paquet Debian si disponible, sinon depot officiel GitHub.
RUN apt-get update \
 && (apt-get install -y --no-install-recommends gh \
     || (curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
           -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
         && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
         && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
              > /etc/apt/sources.list.d/github-cli.list \
         && apt-get update \
         && apt-get install -y --no-install-recommends gh)) \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /home/hermes
