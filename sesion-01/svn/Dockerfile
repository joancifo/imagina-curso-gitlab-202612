# Servidor SVN del laboratorio (Sesión 1)
# Simula el repositorio SVN monolítico de la empresa: producto estándar (core)
# y personalizaciones (custom) en un único repositorio.
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends subversion ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

COPY conf/ /etc/svn-lab/
COPY seed.sh entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/seed.sh /usr/local/bin/entrypoint.sh

EXPOSE 3690
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
