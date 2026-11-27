# Informe Nodo Ruta — Mentoría (EstudIA Reto 2)

**Autor en formación:** José García (jfgarci2)  
**Rol objetivo:** Analytics Engineer + base DevOps / Data Engineer  
**Modalidad:** laboratorio local (Docker) → Git → CI → diseño AWS (Terraform sin apply)  
**Regla de costo:** no contratar recursos de pago; no `terraform apply`.

Este informe crece por capítulos. Las figuras están en `docs/figuras/` (ASCII/Mermaid exportables a PNG para la presentación).

---

## Capítulo 1 — ¿Dónde corro los comandos? ¿Qué es Docker / Compose?

### 1.1 Dónde ejecutar (Windows)

| Herramienta | Dónde | Para qué en este reto |
|---|---|---|
| **Windows PowerShell** | Carpeta del proyecto `...\RETO 2\16` | Docker Compose, Python (`datos.py`, `verificar_servicio.py`) |
| Docker Desktop | Icono ballena; “Engine running” | Motor que crea/corre contenedores |
| Ubuntu (WSL) | Más adelante | Terraform (`fmt`, `init -backend=false`, `validate`) |
| GitHub (web) | Navegador | Remoto del repo (Fase 2+) |
| AWS consola | **Aún no** | Diseño en código primero; cuenta solo si el curso lo exige y con límites |

**Respuesta corta:** sí — los comandos de esta fase van en **Windows PowerShell**.

Aviso frecuente al abrir PowerShell (`profile.ps1` / execution policy): no impide `docker compose`. Cuando usemos `scripts/pruebas.ps1`, ajustaremos la política solo para el usuario actual si hace falta.

### 1.2 Mapa mental (empresa vs este lab)

```text
Empresa pide:          En este reto practicamos:
-----------------      ---------------------------
Servicio reproducible  Docker + Compose local
Fallos observables     I02–I05 + evidencias JSON
Código versionado      Git + GitHub
Pruebas automáticas    GitHub Actions (CI)
Infra como código      Terraform en infra/ (sin apply)
Observabilidad         logs Compose → CloudWatch (diseño)
Datos fuera del app    bind mount → S3 versionado (diseño)
```

### 1.3 Docker — qué es y por qué lo usan

**Qué es:** empaqueta la aplicación y lo que necesita para correr en una **imagen**. Al ejecutarla nace un **contenedor**.

**Por qué (empresa):** mismo artefacto en laptop, CI y nube → menos “en mi máquina sí funciona”.

**Analogía:** no mandas ingredientes sueltos; mandas el plato ya montado (imagen) y lo sirves en varios restaurantes (contenedores).

| Término | Significado simple | En este repo |
|---|---|---|
| Imagen | Plantilla inmutable | Construida con `Dockerfile` |
| Contenedor | Proceso vivo de esa plantilla | `app1`, `app2` |
| Puerto | Puerta de entrada | Dentro: `8080`; en tu PC el proxy: `8090` |
| Bind mount | Archivo del PC montado en el contenedor | `data/pedidos.json` → `/data/pedidos.json` |
| Healthcheck | El motor pregunta “¿estás sano?” | GET interno a `/health` |

Figura: `docs/figuras/01_docker_concepto.txt`

### 1.4 Docker Compose — qué es

**Qué es:** un archivo YAML que describe **varios servicios** (apps + proxy), redes, volúmenes, puertos y salud, y los levanta juntos.

**Por qué:** un solo comando reproduce el MVP de 2 instancias + balanceador.

**Analogía:** interruptor maestro de un local: enciende portero (NGINX) + 2 cajeros (app1/app2) con las reglas del plano.

Archivo del reto: `ayuda_opcional/compose.yaml`  
Proxy: puerto host `127.0.0.1:8090` → contenedor `80` (porque el 8080 del PC estaba ocupado).

Figura: `docs/figuras/02_compose_nodo_ruta.txt`

### 1.5 Flujo de arranque (comandos PowerShell)

Trabajar siempre desde:

```powershell
cd "D:\PROJECTS-ANALITYICS ENGINEER\CURSO ESTUDIA IA\RETO 2\16"
```

#### A) Preparar copia de datos (solo una vez)

```powershell
python scripts/datos.py preparar
```

- Copia `pedidos.json` (raíz, no tocar) → `data/pedidos.json`.
- Si responde que **ya existe**, es correcto: no se sobrescribe. Continuar.

#### B) Levantar el laboratorio

```powershell
docker compose -f ayuda_opcional/compose.yaml up -d --build
```

| Flag | Significado |
|---|---|
| `-f ...` | Usa ese archivo Compose |
| `up` | Crea/arranca servicios |
| `-d` | Segundo plano (detached) |
| `--build` | Reconstruye imagen si cambió el `Dockerfile` |

#### C) Ver estado

```powershell
docker compose -f ayuda_opcional/compose.yaml ps
```

**Esperado:** 3 filas (`app1`, `app2`, `proxy`). Apps en `(healthy)` tras ~15–30 s.  
**Antes (tu captura):** solo encabezados → stack apagado.

Figura: `docs/figuras/03_flujo_comandos_arranque.txt`

### 1.6 Bitácora de evidencia (llenar contigo)

| Fecha | Paso | Resultado | Nota |
|---|---|---|---|
| 2026-11-27 | `compose ps` | Vacío | Motor ON, stack OFF |
| 2026-11-27 | `up -d --build` | OK | Imágenes app1/app2 Built |
| 2026-11-27 | contenedores | OK | app1 Healthy, app2 Healthy, proxy Started |
| 2026-11-27 | I01 | CUMPLE | `evidencias/inicio_20261127.json` app1+app2 |
| 2026-11-27 | I02 stop app1 | CUMPLE | 12:52:16 stop → 12:53:08 verify; `fallo_app1.json` solo app2 |
| 2026-11-27 | I03 start app1 | CUMPLE | healthy ~27s; `recupera_app1.json` app1+app2 |
| 2026-11-27 | I04 force-recreate app1 | CUMPLE | `antes_recreate` + `despues_recreate`; datos fuera del contenedor |
| 2026-11-27 | I05 respaldar | OK | `respaldos/20261127_131020_816838.json` + sha256 |
| 2026-11-27 | I05 simular-error | REVISAR | `error_datos.json` (esperado: datos rotos) |
| 2026-11-27 | I05 restaurar | CUMPLE | `despues_restaurar.json` app1+app2 |
| 2026-11-27 | I06 RUNBOOK | OK | `RUNBOOK.md` (instrucciones equipo) |
| 2026-11-27 | Script auto | OK | `scripts/pruebas.ps1` (mentoría; no obligatorio guía) |
| 2026-11-27 | Fase 2 GitHub | OK | repo https://github.com/jfgarci2/nodo-ruta-reto2 |
| 2026-11-27 | Fase 3 CI | creado | `.github/workflows/ci.yml` (Terraform se activa en F4) |

### 1.7 Empaquetar ≠ datos vivos (muy importante)

El `Dockerfile` hace `COPY pedidos.json` dentro de la imagen (capa empaquetada).  
Compose, al arrancar, **monta encima** `data/pedidos.json` del PC (`read_only: true`).

En runtime gana el montaje del host. Por eso I04 (recrear contenedor) conserva la versión: el archivo vive en el PC.

Figura: `docs/figuras/04_imagen_vs_bind_mount.txt`

Dos instancias = **misma imagen**, distinto `INSTANCE_ID` (`app1` / `app2`) y mismo archivo de datos compartido.

---

### 1.8 Proxy y NGINX (conceptos)

| Término | Qué es | En este lab |
|---|---|---|
| **Proxy** | Intermediario: tú hablas con él; él habla con las apps | Contenedor `proxy` |
| **Reverse proxy** | El proxy está delante de *tus* servidores (no de internet ajeno) | NGINX delante de app1/app2 |
| **NGINX** | Programa que hace reverse proxy + balanceo | Imagen `nginx:1.28-alpine` |
| **Upstream** | Lista de backends (app1, app2) | Bloque `upstream aplicaciones` en `nginx.conf` |
| **Balanceo** | Reparte peticiones entre instancias | Round-robin hacia app1:8080 y app2:8080 |

Puerto: tú usas **8090** (host) → NGINX **80** (dentro) → apps **8080** (red Docker).  
Si abres `127.0.0.1:8080` en el navegador, **no** es el proxy de Compose (ese es 8090); 8080 del PC puede ser otro proceso.

Figura: `docs/figuras/05_proxy_nginx.txt`

---

## Capítulos siguientes (se irán añadiendo)

2. Pruebas I01–I06 + logs + RTO local  
3. Git / GitHub (qué subir y qué no)  
4. CI con GitHub Actions  
5. Diseño AWS (ALB, Fargate, S3) + Terraform sin apply  
6. Costos (factores, sin precios inventados) + pitch 3 min  

---

## Glosario rápido (Cap. 1)

- **MVP:** versión mínima que demuestra el objetivo del reto.  
- **Proxy / balanceador:** reparte peticiones entre instancias.  
- **SPOF (punto único de fallo):** PC, proxy único, un solo archivo de datos.  
- **RTO:** tiempo hasta volver a atender tras un fallo.
