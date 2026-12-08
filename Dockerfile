
# Use Nginx base image
FROM nginx:alpine

# Copy HTML application
COPY . /usr/share/nginx/html/index.html

# Expose application port
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]

