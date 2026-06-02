FROM node:20-alpine AS build

WORKDIR /app

# Copiar dependencias primero (mejor cache)
COPY package*.json ./
RUN npm install

# Copiar el resto del proyecto
COPY . .

# Variable de entorno para Vite (opcional)
ARG VITE_API_URL
ENV VITE_API_URL=$VITE_API_URL

# Construir la app para producción
RUN npm run build

# ================================
# Etapa 2: Servir con Nginx
# ================================
FROM nginx:alpine

# Copiar los archivos del build al servidor Nginx
COPY --from=build /app/dist /usr/share/nginx/html

# Configuración de Nginx para React Router (SPA)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
