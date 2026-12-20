# Imagen del portal AgendaTurnos (sitio estático con Nginx)
# Versión fija de Nginx en vez de "latest" para que el build sea reproducible
FROM nginx:1.30-alpine

# Copia la página principal, los estilos y la ruta de verificación
COPY src/ /usr/share/nginx/html/

# Nginx escucha en el puerto 80 dentro del contenedor
EXPOSE 80
