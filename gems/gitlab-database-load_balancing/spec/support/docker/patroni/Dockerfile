FROM postgres:17

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-psycopg2 \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install patroni[consul]==4.0.6 --break-system-packages # We should use a venv but this is the only thing running in this container so why not?

COPY run.sh /run.sh
USER postgres

EXPOSE 5432 8008

CMD ["bash", "/run.sh"]
