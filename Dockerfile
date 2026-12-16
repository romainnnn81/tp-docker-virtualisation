FROM wordpress:latest
HEALTHCHECK CMD curl -f http://localhost/
