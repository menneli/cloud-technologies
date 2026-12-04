# Зафиксированная версия; unprivileged-вариант работает не от root (порт 8080)
FROM nginxinc/nginx-unprivileged:1.27.3-alpine

# Конфиг и статика; статика последним слоем (меняется чаще)
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY html/ /usr/share/nginx/html/

EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/ >/dev/null || exit 1
