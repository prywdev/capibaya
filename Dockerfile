# Usamos una imagen ligera de Nginx
FROM nginx:alpine

# Copiamos los archivos exportados de Godot al directorio que lee Nginx
COPY build/web/ /usr/share/nginx/html

# Exponemos el puerto 80 para la web
EXPOSE 80
