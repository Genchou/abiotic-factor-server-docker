#!/bin/bash

# Ensure correct ownership of the server directory
chown -R abiotic:abiotic /home/abiotic/abioticserver

# Run SteamCMD update as the abiotic user
su - abiotic -c "/usr/games/steamcmd +@sSteamCmdForcePlatformType windows +force_install_dir /home/abiotic/abioticserver +login anonymous +app_update 2857200 +quit"

# Construct the launch arguments
LAUNCH_ARGS="-log -useperfthreads -NoAsyncLoadingThread"
LAUNCH_ARGS="${LAUNCH_ARGS} -MaxServerPlayers=${MAX_PLAYERS}"
LAUNCH_ARGS="${LAUNCH_ARGS} -PORT=${PORT}"
LAUNCH_ARGS="${LAUNCH_ARGS} -QUERYPORT=${QUERY_PORT}"
LAUNCH_ARGS="${LAUNCH_ARGS} -WorldSaveName=${WORLD_NAME}"

if [ -n "${SERVER_PASSWORD}" ]; then
    LAUNCH_ARGS="${LAUNCH_ARGS} -ServerPassword=${SERVER_PASSWORD}"
fi

if [ -n "${SERVER_NAME}" ]; then
    LAUNCH_ARGS="${LAUNCH_ARGS} -SteamServerName=\"${SERVER_NAME}\""
fi

if [ "${USE_TCP}" = "true" ]; then
    LAUNCH_ARGS="${LAUNCH_ARGS} -tcp"
fi

# Execute the server via Xvfb and Wine as the abiotic user
echo "Starting Abiotic Factor Server with arguments: ${LAUNCH_ARGS}"
exec su - abiotic -c "xvfb-run --server-args='-screen 0 1024x768x24' wine64 /home/abiotic/abioticserver/AbioticFactor/Binaries/Win64/AbioticFactorServer-Win64-Shipping.exe ${LAUNCH_ARGS}"