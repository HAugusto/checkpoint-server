ARG NODE_VERSION=24.6.0

FROM node:${NODE_VERSION}-alpine as base

WORKDIR /usr/src/app


#########################################################################

FROM base AS deps

RUN --mount=type=bind,source=package.json,target=package.json \
    --mount=type=bind,source=yarn.lock,target=yarn.lock \
    --mount=type=cache,target=/root/.yarn \
    yarn install --production --frozen-lockfile


#########################################################################

FROM base AS build

RUN --mount=type=bind,source=package.json,target=package.json \
    --mount=type=bind,source=yarn.lock,target=yarn.lock \
    --mount=type=cache,target=/roor/.yarn \
    yarn install --frozen-lockfile

COPY . .
RUN yarn run build


#########################################################################

FROM base AS production

ENV NODE_ENV production

COPY package.json ./
COPY --from=deps /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/ ./

EXPOSE 3000

CMD ["yarn", "start"]
