FROM debian:bookworm

# Install nginx
RUN apt-get update && apt-get install -y nginx

# Run nginx in foreground
CMD [ "nginx", "-g", "daemon off;" ]
