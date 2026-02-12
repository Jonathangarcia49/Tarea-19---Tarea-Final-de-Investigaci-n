FROM node:18-alpine

# Instalar herramientas de compilación
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    gcc \
    musl-dev

# Crear directorio de trabajo
WORKDIR /app

# Copiar SOLO package.json y package-lock.json
COPY package.json package-lock.json* ./

# Instalar dependencias DENTRO del contenedor
# Esto compilará bcrypt para Linux Alpine
RUN npm cache clean --force && \
    npm install --build-from-source && \
    npm rebuild bcrypt --build-from-source

# Copiar el código fuente
COPY . .

# Crear directorios necesarios
RUN mkdir -p uploads/books uploads/students logs && \
    chmod -R 755 uploads logs

# Exponer puerto
EXPOSE 3000

# Variables de entorno
ENV NODE_ENV=production

# Usuario no-root (seguridad)
USER node

# Comando de inicio
CMD ["node", "server.js"]
