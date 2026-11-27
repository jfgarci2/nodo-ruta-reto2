# RUNBOOK — Nodo Ruta (laboratorio local)

Manual para que **otro integrante** levante y pruebe el MVP sin adivinar.
Caso ficticio EstudIA. **No** es alta disponibilidad real: un solo PC sigue siendo punto único de fallo.

## Requisitos

- Windows + PowerShell
- Docker Desktop con **Engine running**
- Python 3 (`python` o `py`)
- Carpeta del proyecto con `app.py` y `ayuda_opcional/`

## Puertos

| Dónde | Puerto |
|---|---|
| Proxy en el PC | `127.0.0.1:8090` → contenedor 80 |
| Apps dentro de Docker | 8080 |
| URL de pruebas | `http://127.0.0.1:8090/pedidos` |

> Si en otro PC el 8080 del host está libre, Compose podría usar 8080; en este equipo usamos **8090**.

## 0. Ir a la carpeta

```powershell
cd "D:\PROJECTS-ANALITYICS ENGINEER\CURSO ESTUDIA IA\RETO 2\16"
```

## 1. Datos de trabajo

```powershell
python scripts/datos.py preparar
```

Si dice que `data/pedidos.json` ya existe → OK, continuar.

## 2. Levantar stack

```powershell
docker compose -f ayuda_opcional/compose.yaml up -d --build
```

```powershell
docker compose -f ayuda_opcional/compose.yaml ps
```

Esperar `app1` y `app2` en **(healthy)** y `proxy` Up.

## 3. Pruebas mínimas (I01–I05)

Usar **nombres nuevos** en `--salida` si el archivo ya existe.

### I01 — Ambas instancias

```powershell
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --esperadas app1,app2 --salida evidencias/inicio_runbook.json
```

Esperado: `CUMPLE`, instancias app1 y app2.

### I02 — Caída de app1

```powershell
Get-Date -Format HH:mm:ss
docker compose -f ayuda_opcional/compose.yaml stop app1
Get-Date -Format HH:mm:ss
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --esperadas app2 --salida evidencias/fallo_app1_runbook.json
docker compose -f ayuda_opcional/compose.yaml ps
```

Esperado: `CUMPLE` solo con app2. Anotar errores breves si aparecen.

### I03 — Recuperar app1

```powershell
docker compose -f ayuda_opcional/compose.yaml start app1
docker compose -f ayuda_opcional/compose.yaml ps
```

Cuando esté healthy:

```powershell
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --esperadas app1,app2 --salida evidencias/recupera_app1_runbook.json
```

### I04 — Recrear contenedor (datos fuera)

```powershell
docker compose -f ayuda_opcional/compose.yaml up -d --force-recreate app1
docker compose -f ayuda_opcional/compose.yaml ps
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --esperadas app1,app2 --salida evidencias/despues_recreate_runbook.json
```

Esperado: sigue `datos-v1` (versión en el JSON de respuesta).

### I05 — Respaldo, error de datos, restauración

```powershell
python scripts/datos.py respaldar
```

Anotar la ruta impresa (ej. `respaldos\YYYYMMDD_....json`).

```powershell
python scripts/datos.py simular-error
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --salida evidencias/error_datos_runbook.json
```

Esperado: `REVISAR` / fallos (503). Ambas instancias leen el mismo archivo.

```powershell
python scripts/datos.py restaurar --respaldo respaldos/ARCHIVO.json
python scripts/verificar_servicio.py http://127.0.0.1:8090/pedidos --esperadas app1,app2 --salida evidencias/despues_restaurar_runbook.json
```

Sustituir `ARCHIVO.json` por el nombre real del respaldo.

## 4. Logs (observación)

```powershell
docker compose -f ayuda_opcional/compose.yaml logs --tail 50
```

En líneas `proxy-1`: mirar `GET /pedidos`, código HTTP y `upstream=...`.

## 5. Apagar solo este proyecto

```powershell
docker compose -f ayuda_opcional/compose.yaml down
```

No usar `docker system prune`. Quedan `data/`, `respaldos/`, `evidencias/`.

## Mapa mental

```text
Tú --:8090--> NGINX --balancea--> app1 / app2
                    |
              data/pedidos.json (PC, bind mount)
                    |
              respaldos/ (copias + sha256)
```

## Diferencias que deben explicar

| Fallo | Qué pasa |
|---|---|
| `stop app1` | Sigue app2 (proxy) |
| `simular-error` | Fallan las dos (dato compartido) |
| `--force-recreate` | Contenedor nuevo; datos en `data/` siguen |

## Contacto / evidencias

Guardar JSON de `evidencias/` y completar `PLANTILLA_EVIDENCIAS.md`.
Informe de mentoría: `docs/INFORME_NODO_RUTA.md`.
