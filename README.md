# Curso: Control de Versiones con Git y GitLab Self-Managed

Material práctico del curso impartido por Joan Cifo (Imagina Formación).

| Carpeta | Contenido |
|---|---|
| [`sesion-01/`](sesion-01/README.md) | Laboratorio: migración SVN -> Git (Core y Custom) y puente bidireccional SVN <-> GitLab |
| [`sesion-02/`](sesion-02/README.md) | Comandos paso a paso, en solo lectura, contra vuestro GitLab: configuración, histórico, puente SVN y plan de backup. No necesita Docker |
| [`sesion-04/`](sesion-04/README.md) | Ejercicios por niveles y laboratorio: pipeline de calidad para PHP. Solo navegador |
| [`sesion-05/`](sesion-05/README.md) | Ejercicios en directo: Work Items, tablero, Merge Requests, avisos y plantillas para vuestro proyecto. Solo navegador |
| [`sesion-06/`](sesion-06/README.md) | Bloque 2. Laboratorios en directo: Git por dentro, configuración del puesto, token, finales de línea, Core y Custom y primer push. Git Bash y VS Code |

## Dónde ejecutar el laboratorio de la Sesión 1

En el **servidor dedicado del curso** o en un equipo con Docker. **Nunca en un servidor de producción**: aunque el laboratorio no publica puertos ni toca otros servicios, es software de formación con credenciales de prueba.

## Requisitos de la Sesión 1

- Linux con Docker Engine 24 o superior y el plugin Docker Compose v2 (`docker compose version`).
- Usuario con permiso para usar Docker (grupo `docker`).
- Bash. En Windows o macOS con Docker Desktop: Git Bash o WSL.
- Para construir las imágenes: acceso a Docker Hub (`ubuntu:24.04`) y a los repositorios de paquetes de Ubuntu. Solo hace falta la primera vez.

Consumo medido por alumno: menos de 10 MB de RAM en reposo (límite configurado: 768 MB). Las imágenes ocupan unos 1,1 GB en total y se comparten entre todos los alumnos del servidor.

## Preparación del servidor antes de la Sesión 1 (5 minutos)

```bash
git clone <URL-de-este-repositorio> curso-git-gitlab
cd curso-git-gitlab/sesion-01
./lab.sh construir          # construye las imágenes una sola vez para todos
./lab.sh arrancar prueba
./lab.sh solucion prueba    # debe terminar con "Resultado: 15/15"
./lab.sh parar prueba
```

Si `./lab.sh solucion prueba` termina en 15/15, el servidor está listo para todo el grupo.
