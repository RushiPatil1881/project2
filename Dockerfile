
# Use Nginx base image
FROM nginx:alpine

# Copy HTML application
COPY . .

# Expose application port
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]

