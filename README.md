
# DevSecOps Spring Boot Lab

![Java](https://img.shields.io/badge/Java-25-orange)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.0.9-green)
![Docker](https://img.shields.io/badge/Docker-Containers-blue)
![Falco](https://img.shields.io/badge/Falco-0.45.2-blue)
![eBPF](https://img.shields.io/badge/Driver-Modern%20eBPF-purple)
![CI](https://github.com/gabomur88/devsecops-springboot-lab/actions/workflows/primero.yml/badge.svg)

Laboratorio integral de DevSecOps desarrollado durante el
Modulo 4 de la Especialidad DevOps de Educomser.

El proyecto implementa seguridad en el ciclo de desarrollo
de microservicios Spring Boot, incluyendo analisis de
vulnerabilidades, Container Hardening, Policy as Code,
Security Gates, validacion continua y Runtime Security.

## Tecnologias

- Java 25
- Spring Boot 4.0.9
- Maven y JUnit
- Docker y Docker Compose
- GitHub Actions
- Trivy
- SARIF
- Conftest
- Open Policy Agent (OPA)
- Rego
- Falco 0.45.2
- Modern eBPF
- Ubuntu WSL2

## Arquitectura

```mermaid
flowchart TD
    A[GitHub Repository] --> B[GitHub Actions]
    B --> C[Trivy Filesystem Scan]
    C --> D[Conftest / OPA]
    D --> E[Maven Build and Test]
    E --> F[Docker Build]
    F --> G[Trivy Image Scan]
    G --> H[Trivy IaC Scan]
    H --> I[SARIF Reports]
    I --> J[Security Gates]
    J --> K[Integration Smoke Test]
    K --> L[Cleanup]
    L --> M[Falco Rules Validation]
    M --> N[Falco Dry Run]
```

Arquitectura de seguridad en tiempo de ejecucion:

```mermaid
flowchart TD
    A[Docker Containers] --> B[Linux Kernel]
    B --> C[Modern eBPF]
    C --> D[Falco 0.45.2]
    E[Custom YAML Rules] --> D
    D --> F[Runtime Security Alerts]
    F --> G[Local Evidence]
```

## Estructura del proyecto

```text
devsecops-springboot-lab/
├── .github/
│   └── workflows/
│       └── primero.yml
├── evidence/
├── pedido-service/
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── producto-service/
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── policy/
├── rules/
│   └── springboot-runtime.yaml
├── scripts/
│   ├── falco.sh
│   └── smoke.sh
├── tests/
│   └── falco/
│       └── FalcoTest.java
├── .gitignore
├── compose.yaml
└── README.md
```

## Microservicios

| Servicio | Puerto | Endpoint |
|---|---|---|
| producto-service | 7070 | /api/productos |
| pedido-service | 7071 | /api/pedidos |

## Ejecucion local

```bash
docker compose build
docker compose up -d
docker compose ps
```

## Pruebas funcionales

```bash
curl http://localhost:7070/api/productos
curl http://localhost:7071/api/pedidos

curl http://localhost:7070/actuator/health
curl http://localhost:7071/actuator/health

bash scripts/smoke.sh
```

## Container Hardening

Medidas de seguridad implementadas:

- Docker Multi-stage Builds.
- Ejecucion con UID 10001, usuario no root.
- Eliminacion de capacidades Linux.
- Configuracion no-new-privileges.
- Puertos publicados en loopback.
- Separacion entre imagenes de compilacion y ejecucion.
- Validacion automatizada de Dockerfiles.

## Policy as Code

Conftest evalua los Dockerfiles mediante politicas Rego.

```bash
docker run --rm \
  -v "$PWD:/project:ro" \
  -w /project \
  openpolicyagent/conftest:v0.71.1 \
  test --parser dockerfile \
  producto-service/Dockerfile \
  pedido-service/Dockerfile
```

Politicas implementadas:

- Declarar USER en la etapa final.
- Prohibir la ejecucion como root.
- Prohibir ADD.
- Prohibir la etiqueta latest explicita.

Resultados verificados:

| Prueba | Resultado |
|---|---|
| Prueba positiva | 8 tests, 8 passed |
| Prueba negativa | 4 tests, 3 failures |
| Incumplimiento de politicas | Exit code 1 |

## DevSecOps CI/CD

El pipeline de GitHub Actions incorpora:

1. Checkout del repositorio.
2. Trivy Filesystem Scan.
3. Validacion de Dockerfiles con Conftest.
4. Compilacion y pruebas Maven.
5. Construccion de imagenes Docker.
6. Escaneo de vulnerabilidades de ambas imagenes.
7. Escaneo de configuraciones IaC.
8. Generacion de reportes SARIF.
9. Security Gates HIGH y CRITICAL.
10. Integration Smoke Testing.
11. Cleanup.
12. Descarga de Falco 0.45.2.
13. Listado de campos disponibles en Falco.
14. Validacion de reglas personalizadas.
15. Falco Dry Run.

La validacion de Falco en CI comprueba las reglas y
la configuracion sin realizar captura efectiva de
eventos del kernel.

Las pruebas runtime se ejecutan localmente mediante
Docker y Modern eBPF.

## Vulnerability Remediation

La primera ejecucion del pipeline fallo debido a
vulnerabilidades detectadas en las dependencias Java.

Se actualizaron ambos microservicios de Spring Boot
3.5.16 a Spring Boot 4.0.9.

Resultados:

- Pipeline inicial: Failure.
- Pipeline corregido: Success.
- Security Gates conservados.
- Pruebas unitarias conservadas.
- Validacion de seguridad automatizada.

## Runtime Security con Falco

Falco proporciona deteccion de comportamientos
sospechosos durante la ejecucion de contenedores,
utilizando eventos del kernel Linux.

### Entorno validado

| Componente | Version |
|---|---|
| Sistema operativo | Ubuntu WSL2 |
| Kernel | 6.18.33.2-microsoft-standard-WSL2 |
| Falco inicial | 0.38.0 |
| Falco funcional | 0.45.2 |
| Driver | Modern eBPF |
| Soporte BTF | Disponible |

### Verificacion del kernel

```bash
uname -r
ls -lh /sys/kernel/btf/vmlinux
```

### Validacion de reglas

```bash
docker run --rm \
  --entrypoint /usr/bin/falco \
  -v "$PWD/rules:/rules:ro" \
  falcosecurity/falco:0.45.2 \
  --validate /rules/springboot-runtime.yaml
```

### Iniciar Falco

Desde la terminal principal:

```bash
bash scripts/falco.sh
```

Desde una segunda terminal:

```bash
docker ps --filter name=falco-runtime
docker logs --tail 40 falco-runtime
```

### Reiniciar un contenedor Falco existente

```bash
docker start -a falco-runtime
```

## Reglas personalizadas de Falco

Las reglas se encuentran en:

```text
rules/springboot-runtime.yaml
```

Se implementaron seis reglas de seguridad runtime.

| Nro | Regla | Prioridad | Estado |
|---|---|---|---|
| 1 | Shell dentro del contenedor | CRITICAL | Validada |
| 2 | Procesos sospechosos | WARNING | Validada |
| 3 | Escritura en /etc | ERROR | Validada |
| 4 | Acceso al Docker Socket | CRITICAL | Validada mediante simulacion |
| 5 | Lectura de archivos sensibles | WARNING | Validada |
| 6 | Procesos hijos inesperados de Java | NOTICE | Validada |

Resultado experimental: 6 de 6 reglas generaron alertas.

## Runtime Security Testing

Las pruebas se ejecutan en contenedores desechables
para evitar modificaciones sobre los microservicios
principales.

Falco debe permanecer activo durante las pruebas.

### Regla 1: Shell dentro del contenedor

```bash
docker run --rm alpine:3.21 \
  sh -c 'echo Falco-Test'
```

Resultado esperado: CRITICAL.

### Regla 2: Procesos sospechosos

```bash
docker run --rm alpine:3.21 \
  wget --help
```

Resultado esperado: WARNING.

### Regla 3: Escritura en /etc

```bash
docker run --rm alpine:3.21 \
  sh -c 'echo test > /etc/falco-test.conf'
```

Resultado esperado: ERROR.

### Regla 4: Acceso al Docker Socket

```bash
docker run --rm alpine:3.21 \
  sh -c 'touch /var/run/docker.sock; cat /var/run/docker.sock'
```

Resultado esperado: CRITICAL.

La prueba utiliza un archivo ficticio dentro de un
contenedor aislado. No se concede acceso al socket
real de Docker al contenedor de prueba.

Falco monta el socket real de Docker para obtener
metadatos de los contenedores monitorizados.

La simulacion verifica la deteccion basada en la
ruta del archivo, no una conexion real al daemon.

### Regla 5: Lectura de archivos sensibles

```bash
docker run --rm alpine:3.21 \
  cat /etc/passwd
```

Resultado esperado: WARNING.

### Regla 6: Procesos hijos inesperados de Java

Se desarrollo una aplicacion Java independiente:

```text
tests/falco/FalcoTest.java
```

La aplicacion utiliza ProcessBuilder para ejecutar
un proceso hijo dentro de un contenedor Java 25.

```bash
docker run --rm \
  --name falco-java-test \
  -v "$PWD/tests/falco:/app:ro" \
  -w /app \
  eclipse-temurin:25-jdk \
  java FalcoTest.java
```

Resultado observado:

```text
Notice [ALERTA]
Proceso padre: java
Proceso hijo: jspawnhelper
Contenedor: falco-java-test
```

Tambien se observo una alerta CRITICAL durante
la posterior ejecucion de sh.

jspawnhelper es un componente legitimo de Java
utilizado durante la creacion de procesos.

Este resultado demuestra la necesidad de ajustar
las reglas de seguridad al comportamiento real
de cada aplicacion.

## Integracion de Falco con GitHub Actions

El archivo:

```text
.github/workflows/primero.yml
```

incorpora los siguientes pasos:

- Pull Falco Docker Image.
- List Falco Fields.
- Validate Falco Custom Rules.
- Falco Dry Run.

La integracion permite detectar errores en la
definicion de reglas de seguridad antes de su
utilizacion en entornos runtime.

La captura efectiva de eventos eBPF se realiza
localmente y no forma parte del Dry Run del CI.

## Troubleshooting

### 1. Conflictos de puertos

Durante el laboratorio se identificaron conflictos
de puertos con procesos Java de otros proyectos.

Herramientas utilizadas:

- curl
- ss
- ps
- grep
- docker logs
- kill
- docker compose

### 2. Pruebas unitarias desactualizadas

Se corrigieron errores de compilacion causados por
pruebas unitarias desactualizadas durante la
actualizacion de Spring Boot.

### 3. Error DKMS en WSL2

Falco 0.38.0 intento compilar el driver tradicional
del kernel mediante DKMS.

Error observado:

```text
Your kernel headers cannot be found
Failed to build all requested drivers
```

Solucion:

- Evitar la compilacion del modulo tradicional.
- Utilizar Modern eBPF.
- Ejecutar directamente el binario Falco durante
  las validaciones de reglas.

### 4. Error de inicializacion scap_init

Falco 0.38.0 presento el siguiente error al intentar
capturar eventos mediante Modern eBPF:

```text
Opening 'syscall' source with modern BPF probe.
An error occurred in an event source.
Error: Initialization issues during scap_init
```

Solucion aplicada:

- Actualizacion de Falco 0.38.0 a 0.45.2.
- Conservacion del kernel WSL2 existente.
- Validacion de las seis reglas personalizadas.
- Verificacion experimental de captura de eventos.

Resultado:

Falco 0.45.2 permitio iniciar la captura y generar
alertas reales mediante Modern eBPF.

No fue necesario reinstalar WSL2 ni modificar
el kernel.

### 5. Resolucion de dependencias Maven en CI

Durante la cuarta ejecucion del pipeline se
produjo un error en el build de pedido-service.

```text
UnresolvableModelException
RUN mvn -B clean package
Process completed with exit code 1
```

Diagnostico realizado:

- Revision de los Dockerfiles.
- Revision de los cambios del ultimo commit.
- Reconstruccion local de producto-service.
- Verificacion de conectividad con Maven Central.
- Confirmacion de respuesta HTTP 200.

El pipeline se ejecuto nuevamente sin modificar
los archivos POM ni los Dockerfiles.

Resultado: Success.

La causa raiz exacta no fue confirmada. El
comportamiento fue consistente con un fallo
transitorio de resolucion de dependencias.

## Evidencias

Consultar:

```text
evidence/falco-summary.txt
```

Para generar evidencias runtime adicionales:

```bash
mkdir -p evidence

docker logs falco-runtime \
  > evidence/falco-runtime-2026-12-04.log 2>&1
```

Filtrar alertas:

```bash
grep '\[ALERTA\]' \
  evidence/falco-runtime-2026-12-04.log
```

Filtrar eventos de los contenedores de prueba:

```bash
grep '\[ALERTA\]' \
  evidence/falco-runtime-2026-12-04.log | \
  grep -E 'alpine|temurin'
```

Los logs completos se conservan localmente y
deben revisarse antes de publicarlos, ya que
pueden contener informacion de otros contenedores.

## Historial de validacion CI/CD

| Ejecucion | Resultado |
|---|---|
| CI #1 - Laboratorio inicial | Failure |
| CI #2 - Vulnerability Remediation | Success |
| CI #3 - Validacion inicial Falco | Success |
| CI #4 - Integracion Falco runtime y CI | Success |

Ultima validacion funcional registrada:

- Commit: abe6669
- Rama: main
- Workflow: DevSecOps CI
- Duracion: 4 minutos y 44 segundos
- Resultado: Success

## Limitaciones

- Falco monitoriza todos los contenedores visibles.
- Las alertas pueden corresponder a actividad legitima.
- Las reglas no estan limitadas exclusivamente a Spring Boot.
- Falco detecta eventos, pero no los bloquea automaticamente.
- El modo privileged se utiliza con fines educativos.
- El montaje del socket Docker requiere especial cuidado.
- Un montaje read-only del socket no garantiza acceso seguro.
- La regla del Docker Socket utiliza una simulacion de ruta.
- La regla de escritura en /etc no cubre todas las
  modalidades posibles de escritura.
- El pipeline exitoso no implica ausencia absoluta
  de vulnerabilidades.
- La compatibilidad con WSL2 puede variar.
- GitHub Code Scanning es opcional.
- Snyk permanece deshabilitado.
- Falco Dry Run no equivale a una prueba runtime en CI.

## Mejoras futuras

- Restringir las reglas Falco a microservicios especificos.
- Reducir falsos positivos en procesos Java.
- Implementar monitorizacion runtime dentro del pipeline.
- Incorporar alertas centralizadas.
- Aplicar controles de minimo privilegio a Falco.
- Integrar Falco con Kubernetes.
- Automatizar la generacion de evidencias de seguridad.

## Limpieza

Detener los microservicios:

```bash
docker compose down
```

Detener Falco:

```bash
docker stop falco-runtime
```

Eliminar el contenedor Falco cuando ya no sea necesario:

```bash
docker rm falco-runtime
```

## Resultados finales

| Componente | Estado |
|---|---|
| Microservicios Spring Boot | Funcional |
| Docker Build | Validado |
| Maven y JUnit | Validado |
| Container Hardening | Implementado |
| Trivy Filesystem Scan | Implementado |
| Trivy Image Scan | Implementado |
| Trivy IaC Scan | Implementado |
| SARIF | Implementado |
| Conftest / OPA / Rego | Validado |
| Security Gates | Implementado |
| Integration Smoke Test | Implementado |
| Falco Modern eBPF | Funcional |
| Reglas Falco | 6/6 validadas |
| Falco CI Validation | Integrado |
| GitHub Actions | Success |

## Referencias

- https://falco.org/docs/
- https://trivy.dev/
- https://www.conftest.dev/
- https://www.openpolicyagent.org/
- https://docs.github.com/actions
- https://spring.io/projects/spring-boot
- https://docs.docker.com/

Repositorio de referencia del docente:

https://github.com/WinTux/20261112

## Estado del proyecto

Laboratorio funcional y validado experimentalmente.

Educomser - Especialidad DevOps

Modulo 4: Monitoreo y Seguridad

Docente: Ing. Ruben Soria

Laboratorios realizados el 3 y 4 de diciembre de 2026,
finalizados durante la madrugada del 5 de diciembre de 2026.
