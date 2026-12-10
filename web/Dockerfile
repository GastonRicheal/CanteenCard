FROM python:3.11-slim

# A normal user, not root: inside the container root can rewrite the code, the log
# and the mounted folders, so one command injection there becomes a root command.
RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin canteencard

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

# Log, export and backup folders, with one sample file in each. No secret is written
# into the image any more: the configuration comes from the environment.
RUN mkdir -p /var/log/canteencard /app/exports /app/backups \
    && touch /var/log/canteencard/app.log \
    && printf 'receipt,kind,amount\n1,transfer,4.50\n2,topup,20.00\n' > /app/exports/transactions-2026-11.csv \
    && printf 'username,role,balance\nadmin,admin,0.00\ncashier.wu,cashier,0.00\nalice,student,20.00\n' \
        > /app/backups/cards_backup.csv \
    && chown -R canteencard:canteencard /app /var/log/canteencard \
    && chmod 0755 /app \
    && chmod 0750 /var/log/canteencard /app/backups \
    && chmod 0640 /var/log/canteencard/app.log /app/backups/cards_backup.csv

USER canteencard

EXPOSE 5000

CMD ["python", "app.py"]
