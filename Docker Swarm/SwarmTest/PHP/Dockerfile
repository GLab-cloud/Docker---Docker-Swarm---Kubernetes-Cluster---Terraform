FROM php:8.3-cli

WORKDIR /app

COPY index.php .

EXPOSE 8085
ENTRYPOINT ["php"]
CMD ["php", "-S", "0.0.0.0:8085", "index.php"]
