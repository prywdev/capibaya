# Usamos una imagen ligera de Nginx
FROM nginx:alpine

# Cabeceras de cache para que las actualizaciones lleguen (ver nginx.conf)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copiamos los archivos exportados de Godot al directorio que lee Nginx
# (exportar con: python tools/export_web.py)
COPY build/web/ /usr/share/nginx/html

# Exponemos el puerto 80 para la web
EXPOSE 80
