# Laboratorio DevSecOps – SistemaVentas

## 1. Preparación
Ubuntu VM dedicada, Docker Engine + Compose, Git, curl, jq. Sin AWS. Desde la raíz del proyecto:

```bash
docker compose build
docker compose up -d
bash scripts/smoke.sh
```

Los dos servicios son ejemplos independientes, no el código original de clase. Java 25, Maven, Spring Boot, puertos 7070 y 7071. Los tests unitarios se ejecutan durante el build.

## 2. Policy as Code
```bash
docker run --rm -v "$PWD:/project:ro" openpolicyagent/conftest:v0.71.1 test --parser dockerfile producto-service/Dockerfile pedido-service/Dockerfile
```
Prueba negativa: crea una copia temporal del Dockerfile sin USER y ejecuta Conftest sobre ella; debe fallar. No cambies el Dockerfile definitivo.

## 3. GitHub Actions
Crea un repositorio vacío público (sin README) y ejecuta git init -b main, git add ., git commit -m 'DevSecOps lab', git remote add origin URL y git push -u origin main. Revisa Actions. El pipeline conserva los SARIF incluso si un gate falla. Para publicar el SARIF de filesystem en Security, configura la variable de repositorio ENABLE_CODE_SCANNING=true únicamente si Code Scanning está disponible. Los demás SARIF quedan descargables como artefactos. Un hallazgo HIGH/CRITICAL puede hacer fallar el pipeline legítimamente; no se garantiza un build verde. Los escaneos de imagen ignoran vulnerabilidades sin fix para reproducir la clase; filesystem e IaC no. Trivy no es un SAST completo.

## 4. Falco
Usa una VM desechable, no un servidor de producción: Falco tiene privilegios elevados y acceso al socket del host. No montes ese socket en los microservicios. Valida primero:
```bash
docker run --rm --entrypoint /usr/bin/falco -v "$PWD/rules:/lab:ro" falcosecurity/falco:0.45.2 -V /lab/springboot-runtime.yaml
bash scripts/falco.sh
```
En otra terminal ejecuta pruebas inocuas dentro de contenedores de laboratorio:
```bash
docker compose exec producto-service sh -c 'echo prueba'
docker run --rm busybox wget --help
docker run --rm busybox touch /etc/lab-falco-test
docker run --rm busybox sh -c 'test -r /etc/passwd && head -c 1 /etc/passwd >/dev/null'
```
Espera alertas [LAB]. Para la regla del socket no montes el socket real ni intentes escapar: prueba opcional con socket ficticio, no se incluye una prueba automatizada para esa regla. Las reglas tienen alcance general a contenedores del host de laboratorio; no filtran exclusivamente Spring Boot. La lista de procesos permitidos se conserva como en clase, aunque no se utiliza. Puede haber alertas legítimas y solapamiento. Falco alerta, no bloquea.

## 5. Evidencias
Capturas de endpoints, Conftest positivo/negativo, Actions y SARIF, alertas Falco. Anota versiones, hallazgos y correcciones. Los YAML son adaptaciones de las capturas, no transcripciones exactas. La ejecución de Docker, Maven, Conftest y Falco no fue comprobada en el entorno de generación.

## 6. Limpieza
Detén Falco con Ctrl+C en su terminal; docker compose down. No es necesario borrar volúmenes ni imágenes ajenas.

## Referencias
- https://github.com/aquasecurity/trivy-action
- https://falco.org/docs/setup/container/
- https://falco.org/docs/reference/rules/supported-fields/
- https://github.com/open-policy-agent/conftest
