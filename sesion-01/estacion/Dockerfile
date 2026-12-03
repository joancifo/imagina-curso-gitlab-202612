# Estación de trabajo del alumno (Sesión 1)
# Git + git-svn + cliente SVN. Simula el servidor de ejecución del puente SVN <-> GitLab.
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      git git-svn subversion ca-certificates \
      nano vim-tiny less tree diffutils bash-completion \
 && rm -rf /var/lib/apt/lists/*

# Usuario sin privilegios: el puente nunca debe ejecutarse como root
RUN useradd --create-home --shell /bin/bash alumno

COPY bin/ /usr/local/bin/
RUN chmod +x /usr/local/bin/*

# Solo laboratorio: evita prompts interactivos de SVN al guardar credenciales
RUN mkdir -p /home/alumno/.subversion /home/alumno/lab \
 && printf '[global]\nstore-passwords = no\nstore-plaintext-passwords = no\n' > /home/alumno/.subversion/servers \
 && printf 'PS1="\\[\\e[1;34m\\]alumno@estacion\\[\\e[0m\\]:\\w$ "\ncd ~/lab 2>/dev/null\n' >> /home/alumno/.bashrc \
 && chown -R alumno:alumno /home/alumno

# La contraseña de la cuenta técnica del puente la entrega un helper (en producción: gestor de secretos)
ENV GIT_ASKPASS=/usr/local/bin/askpass-puente \
    EDITOR=nano \
    LANG=C.UTF-8

ENTRYPOINT ["/usr/local/bin/entrypoint-estacion"]
CMD ["sleep", "infinity"]
