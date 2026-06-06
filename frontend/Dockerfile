# Etapa 1: compilar la aplicación React con Vite
FROM node:20-alpine AS build

WORKDIR /app

# Se copia package.json primero para que Docker reutilice esta capa si no cambiaron dependencias
COPY 2DAW-TFG-FRONT/frontTFG/package*.json ./
RUN npm ci

COPY 2DAW-TFG-FRONT/frontTFG/ .
RUN npm run build   # Genera los archivos estáticos en /app/dist

# Etapa 2: servir el build con Nginx (imagen final mucho más ligera, sin Node)
FROM nginx:alpine

COPY --from=build /app/dist /usr/share/nginx/html
COPY contenedores/frontend/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
