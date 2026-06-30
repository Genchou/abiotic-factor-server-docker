FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install prerequisites and add WineHQ repositories
RUN apt-get update && apt-get install -y \
    software-properties-common \
    lsb-release \
    wget \
    gnupg2 \
    && mkdir -pm755 /etc/apt/keyrings \
    && wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key \
    && wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources \
    && dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --install-recommends winehq-staging \
    && apt-get install -y cabextract winbind screen xvfb \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install SteamCMD
RUN echo steam steam/question select I AGREE | debconf-set-selections \
    && echo steam steam/license note '' | debconf-set-selections \
    && add-apt-repository multiverse \
    && apt-get update \
    && apt-get install -y steamcmd \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m abiotic

# Prepare server directory
RUN mkdir -p /home/abiotic/abioticserver && chown -R abiotic:abiotic /home/abiotic/abioticserver

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Default environment variables
ENV MAX_PLAYERS=6
ENV PORT=7777
ENV QUERY_PORT=27015
ENV WORLD_NAME=Cascade
ENV SERVER_PASSWORD=""
ENV SERVER_NAME="Abiotic Docker Server"
ENV USE_TCP="true"

VOLUME /home/abiotic/abioticserver
EXPOSE 7777/udp 27015/udp 7777/tcp 27015/tcp

ENTRYPOINT ["/entrypoint.sh"]