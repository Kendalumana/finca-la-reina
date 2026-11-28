# Registro de Ganado – FastAPI Back‑end

## 📋 Descripción
Este proyecto es una API **FastAPI** que permite registrar información de ganado (número de arete, nombre opcional, raza, color, peso, precio por kilo, valor total, fecha y observaciones). Está pensado para ser usado por tu tío y por ti de forma sencilla.

## 🗂️ Estructura del proyecto
```
app/
│   __init__.py
│   database.py          # conexión a PostgreSQL
│   models.py            # modelo SQLAlchemy
│   schemas.py           # esquemas Pydantic
│   crud.py              # rutas CRUD de FastAPI
│   main.py              # punto de entrada de la API
│
│   logo/
│       LogoApp.jpg      # logo de la app (ya copiado)

Dockerfile                # imagen Docker para la API
docker-compose.yml        # orquesta la API + PostgreSQL
requirements.txt          # dependencias Python
logo_artifact.md          # muestra el logo en Markdown
README.md                 # este archivo
```

## 🚀 Cómo ejecutar
### Prerrequisitos
- **Docker** y **Docker Compose** instalados.
- Opcional: `git` si deseas clonar el proyecto.

### Paso a paso
1. **Abrir una terminal** y situarse en el directorio del proyecto:
   ```powershell
   cd C:\Users\Usuario\.gemini\antigravity\brain\29cd89be-7fce-476c-8393-2a48929ce097
   ```
2. **Construir y levantar los contenedores**:
   ```powershell
   docker compose up --build
   ```
   - La base de datos **PostgreSQL** quedará en `localhost:5432` (usuario/clave `postgres`).
   - La API se expondrá en `http://localhost:8000`.
3. **Abrir la documentación interactiva** en tu navegador:
   - `http://localhost:8000/docs` → Swagger UI.
   - `http://localhost:8000/redoc` → ReDoc.
4. **Probar los endpoints** (creación, listado, actualización, borrado) usando la UI o con `curl`/`httpie`.

## 🛠️ Endpoints principales
| Método | Ruta | Descripción |
|--------|------|-------------|
| `POST` | `/ganado/` | Crear un nuevo registro de ganado. |
| `GET`  | `/ganado/` | Listar todos los registros (paginado). |
| `GET`  | `/ganado/{id}` | Obtener un registro por su UUID. |
| `PUT`  | `/ganado/{id}` | Actualizar un registro existente. |
| `DELETE`| `/ganado/{id}`| Eliminar un registro. |

## ⚙️ Configuración de la base de datos
La variable de entorno `DATABASE_URL` se define en `docker‑compose.yml`:
```
DATABASE_URL=postgresql://postgres:postgres@db:5432/postgres
```
Si deseas cambiarla, edita el archivo `docker‑compose.yml` o crea un fichero `.env` en la raíz con la variable.

## 📦 Dependencias (requirements.txt)
```
fastapi==0.115.0
uvicorn[standard]==0.30.5
SQLAlchemy==2.0.35
psycopg2-binary==2.9.9
alembic==1.13.2
pydantic==2.9.2
```

## 🖼️ Logo
El logo está disponible en `app/logo/LogoApp.jpg`. Puedes verlo en el artefacto **[logo_artifact.md](file:///C:/Users/Usuario/.gemini/antigravity/brain/29cd89be-7fce-476c-8393-2a48929ce097/logo_artifact.md)**.

---
**¡Listo!** Todos los archivos y carpetas están ya creados en el directorio de artefactos. Puedes abrir cualquiera de los enlaces en la tabla de contenidos de la conversación para revisarlos o modificarlos.
