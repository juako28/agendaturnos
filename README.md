# AgendaTurnos

Tarea Unidad 3 - DevOps (IACC)

Portal web de información y solicitud de horas médicas para una red de centros de atención ambulatoria. Es un sitio estático servido con Nginx en Docker. Muestra especialidades, horarios disponibles (datos simulados), un formulario de solicitud que no envía datos y el estado del servicio.

Repositorio: https://github.com/juako28/agendaturnos

## Estructura

```
agendaturnos/
├── src/
│   ├── index.html          página principal
│   ├── styles.css          estilos
│   └── verificacion.html   ruta de verificación del servicio
├── .github/workflows/
│   └── ci-cd.yml           pipeline build -> test -> deploy
├── Dockerfile
├── docker-compose.yml
├── .gitignore
├── README.md
└── evidencias/
```

## Requisitos

- Docker Desktop con Docker Compose
- Git
- Un navegador

## Ejecución local

```
git clone https://github.com/juako28/agendaturnos.git
cd agendaturnos
docker compose config
docker compose up -d --build
docker compose ps
```

Abrir en el navegador:

- Página principal: http://localhost:8080
- Verificación: http://localhost:8080/verificacion.html

El contenedor queda `healthy` cuando el healthcheck consigue leer verificacion.html.

## Monitoreo

```
docker logs agendaturnos
docker logs --tail 20 --timestamps agendaturnos
docker stats --no-stream agendaturnos
```

Para generar 20 solicitudes desde PowerShell:

```
1..20 | ForEach-Object { curl.exe -s -o NUL -w "%{http_code} %{time_total}`n" http://localhost:8080/ }
```

## Detener

```
docker compose down
```

## Pipeline (GitHub Actions)

Archivo `.github/workflows/ci-cd.yml`. Se ejecuta con push a main, con pull request hacia main y de forma manual.

1. **build**: valida el docker-compose.yml, construye la imagen y la guarda como artefacto.
2. **test** (depende de build): levanta la imagen y revisa que la página principal tenga su contenido, que verificacion.html responda "Estado: OK" y que una ruta inexistente responda 404.
3. **deploy** (depende de test, solo en push a main): levanta el servicio con Docker Compose usando la misma imagen probada, revisa el estado, genera 20 solicitudes, toma tres mediciones de docker stats, guarda los logs, publica todo como artefacto `evidencias-deploy-N` y elimina el entorno.

En un pull request solo corren build y test; el deploy aparece como omitido.

## Seguridad

- El repositorio no tiene credenciales, tokens ni datos personales.
- El workflow usa permisos de solo lectura.
- La imagen usa una versión fija de Nginx (`nginx:1.30-alpine`).
- El contenedor tiene límite de memoria y CPU y rotación de logs.
