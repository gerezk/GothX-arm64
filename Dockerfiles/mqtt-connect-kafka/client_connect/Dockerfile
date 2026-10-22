FROM openjdk:11.0.16-slim

RUN sed -i \
    -e 's|deb.debian.org/debian-security|archive.debian.org/debian-security|g' \
    -e 's|deb.debian.org/debian |archive.debian.org/debian |g' \
    -e '/bullseye-security/d' \
    -e '/bullseye-updates/d' \
    /etc/apt/sources.list && \
    apt-get -o Acquire::Check-Valid-Until=false update && \
    DEBIAN_FRONTEND=noninteractive apt-get -y install curl nano procps && \
    apt-get clean

COPY JNDI-Exploit-Kit-1.0-SNAPSHOT-all.jar /tmp
COPY FileServer.java /tmp
COPY tools.zip /tmp

ENTRYPOINT ["bash"]
