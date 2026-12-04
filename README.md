# DevSecOps Spring Boot Lab

Laboratorio integral de DevSecOps desarrollado durante el
Modulo 4 de la Especialidad DevOps de Educomser.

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

GitHub -> GitHub Actions -> Trivy Filesystem Scan
-> Conftest -> Docker Build -> Trivy Image Scan
-> Trivy IaC Scan -> SARIF -> Security Gates
-> Integration Smoke Test

Runtime: Docker + Linux Kernel + Modern eBPF + Falco.

## Microservicios

| Servicio | Puerto | Endpoint |
|---|---|---|
| producto-service | 7070 | /api/productos |
| pedido-service | 7071 | /api/pedidos |

## Ejecucion local

    docker compose build
    docker compose up -d
    docker compose ps

## Pruebas funcionales

    curl http://localhost:7070/api/productos
    curl http://localhost:7071/api/pedidos
    curl http://localhost:7070/actuator/health
    curl http://localhost:7071/actuator/health
    bash scripts/smoke.sh

## Container Hardening

- Docker Multi-stage Builds.
- Ejecucion con UID 10001, usuario no root.
- Eliminacion de capacidades Linux.
- no-new-privileges.
- Puertos publicados en loopback.

## Policy as Code

Conftest evalua los Dockerfiles mediante politicas Rego.

    docker run --rm \
      -v "$PWD:/project:ro" \
      -w /project \
      openpolicyagent/conftest:v0.71.1 \
      test --parser dockerfile \
      producto-service/Dockerfile \
      pedido-service/Dockerfile

Politicas implementadas:

- Declarar USER en la etapa final.
- Prohibir la ejecucion como root.
- Prohibir ADD.
- Prohibir la etiqueta latest explicita.

Resultados verificados:

- Prueba positiva: 8 tests, 8 passed.
- Prueba negativa: 4 tests, 3 failures.
- Exit code 1 ante incumplimiento de politicas.

## DevSecOps CI/CD

El pipeline de GitHub Actions incorpora:

1. Trivy Filesystem Scan.
2. Validacion de Dockerfiles con Conftest.
3. Compilacion y pruebas Maven.
4. Construccion de imagenes Docker.
5. Escaneo de vulnerabilidades de ambas imagenes.
6. Escaneo de configuraciones IaC.
7. Generacion de reportes SARIF.
8. Security Gates HIGH y CRITICAL.
9. Smoke Testing.
10. Cleanup.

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

## Runtime Security con Falco

Validado experimentalmente en Ubuntu WSL2 con
kernel 6.18.33.2 y soporte BTF.

Iniciar Falco:

    bash scripts/falco.sh

Reglas personalizadas:

| Regla | Prioridad | Estado |
|---|---|---|
| Shell dentro del contenedor | CRITICAL | Validada |
| Procesos sospechosos | WARNING | Validada |
| Escritura en /etc | ERROR | Validada |
| Acceso al Docker Socket | CRITICAL | Validada |
| Lectura de archivos sensibles | ERROR | Validada |

Las cinco reglas generaron alertas reales.

La prueba del Docker Socket se realizo utilizando
un socket ficticio dentro de un contenedor aislado.

No se monto el socket Docker real en Falco ni en
los microservicios durante estas pruebas.

## Evidencias

Consultar evidence/falco-summary.txt para revisar
el resumen de alertas registradas.

## Troubleshooting

Durante el laboratorio se identifico un conflicto
de puertos con procesos Java de otro proyecto.

Herramientas utilizadas:

- curl
- ss
- ps
- grep
- docker logs
- kill
- docker compose

Tambien se corrigieron errores de compilacion
causados por pruebas unitarias desactualizadas.

## Limitaciones

- Falco monitoriza todos los contenedores visibles.
- Las alertas pueden corresponder a actividad legitima.
- Las capacidades de Falco siguen siendo sensibles.
- El pipeline exitoso no implica ausencia absoluta
  de vulnerabilidades.
- La compatibilidad con WSL2 puede variar.
- GitHub Code Scanning es opcional.

## Limpieza

    docker compose down

## Estado

Laboratorio funcional y validado experimentalmente.

Educomser - Especialidad DevOps
Modulo 4: Monitoreo y Seguridad
Diciembre de 2026
