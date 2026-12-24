# Wrapper build for OWASP NodeGoat, which has no published Docker image.
# This clones NodeGoat itself at build time, pinned to a known commit, so
# `docker compose up --build` works from a plain `git clone` of THIS repo -
# no git submodule to forget to initialize. Mirrors NodeGoat's own upstream
# Dockerfile (node:12-alpine, npm install --production) rather than
# reinventing it.
#
# To track a newer NodeGoat commit: set NODEGOAT_REF in .env (full commit
# SHA, recommended - a branch name works but won't bust Docker's build
# cache on its own), then `docker compose build --no-cache nodegoat`.

FROM node:12-alpine AS build
RUN apk add --no-cache git
ARG NODEGOAT_REF=c5cb68a7084e4ae7dcc60e6a98768720a81841e8
RUN git clone https://github.com/OWASP/NodeGoat.git /usr/src/app \
    && cd /usr/src/app \
    && git checkout "${NODEGOAT_REF}"
WORKDIR /usr/src/app
RUN npm install --production --no-cache

FROM node:12-alpine
ENV USER=node
WORKDIR /home/node/app
COPY --from=build /usr/src/app /home/node/app
RUN chown -R node:node /home/node/app
USER node
EXPOSE 4000
