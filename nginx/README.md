# Nginx Reverse Proxy

This directory contains the Nginx reverse proxy configuration for the application.

## What is Nginx?

Nginx acts as a reverse proxy and load balancer sitting in front of both the backend and frontend services. It provides:

- **Single entry point** for all traffic
- **Load balancing** across multiple backend/frontend replicas
- **Path-based routing** to appropriate services
- **SSL/TLS termination** (when configured)
- **Static asset caching** (when configured)
- **Request/response compression** (gzip enabled)

## Architecture

```
┌─────────────────────────────────────────┐
│          External Traffic               │
│         (Port 80 / 30080)              │
└────────────────┬────────────────────────┘
                 │
         ┌───────▼──────┐
         │     Nginx    │
         │ (Port 80)    │
         │              │
         └──┬───────┬───┘
            │       │
     ┌──────▼──┐   └────────┐
     │ Backend │            │
     │  :8000  │      ┌─────▼────┐
     │         │      │ Frontend │
     │  /api/* │      │  :3000   │
     │  /docs  │      │          │
     └─────────┘      │  /*      │
                      └──────────┘
```

## Routing Configuration

### Backend Routes (API)

All API routes are proxied to the FastAPI backend:

- **`/api/*`** → `http://backend:8000/`
- **`/docs`** → `http://backend:8000/docs` (API documentation)
- **`/openapi.json`** → `http://backend:8000/openapi.json`
- **`/redoc`** → `http://backend:8000/redoc`

### Frontend Routes

All other routes go to the Next.js frontend:

- **`/*`** → `http://frontend:3000/`
- **`/_next/*`** → Next.js static assets and HMR

### Health Check

- **`/health`** → Returns 200 OK (for Kubernetes probes)

## Configuration Files

### nginx.conf

Main nginx configuration with:

- Worker process settings
- HTTP/2 and gzip compression
- Upstream definitions for backend and frontend
- Server block with location rules
- Proxy headers for real IP forwarding

### Dockerfile

Alpine-based nginx image:

- Based on `nginx:1.25-alpine`
- Copies custom configuration
- Runs as non-root user
- Includes health check

## Customization

### Adding SSL/TLS

To add HTTPS support, update `nginx.conf`:

```nginx
server {
    listen 443 ssl http2;
    server_name your-domain.com;
    
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    
    # ... rest of config
}

# Redirect HTTP to HTTPS
server {
    listen 80;
    return 301 https://$host$request_uri;
}
```

### Adding Rate Limiting

```nginx
http {
    limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
    
    server {
        location /api/ {
            limit_req zone=api burst=20 nodelay;
            # ... rest of config
        }
    }
}
```

### Adding Caching

```nginx
http {
    proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=my_cache:10m;
    
    server {
        location / {
            proxy_cache my_cache;
            proxy_cache_valid 200 1h;
            # ... rest of config
        }
    }
}
```

## Testing Locally

### With Docker Compose

```bash
docker compose up nginx
```

Then access:
- Application: http://localhost
- API Docs: http://localhost/docs
- Health: http://localhost/health

### Standalone

```bash
cd nginx
docker build -t my-nginx .
docker run -p 8080:80 my-nginx
```

## Kubernetes Deployment

The nginx service is deployed with:

- **2 replicas** for high availability
- **NodePort service** on port 30080
- **ConfigMap** for configuration injection
- **Health probes** for automatic recovery

### Scaling

```bash
# Scale to 3 replicas
kubectl scale deployment nginx -n hello-minikube --replicas=3
```

### View Logs

```bash
# All nginx pods
kubectl logs -n hello-minikube -l app=nginx -f

# Specific pod
kubectl logs -n hello-minikube nginx-xxxxx-yyyyy -f
```

### Updating Configuration

1. Edit `k8s/nginx-deployment.yaml` ConfigMap section
2. Apply changes:
   ```bash
   kubectl apply -f k8s/nginx-deployment.yaml
   ```
3. Restart nginx pods:
   ```bash
   kubectl rollout restart deployment/nginx -n hello-minikube
   ```

## Performance Tuning

### Worker Connections

Adjust based on expected load:

```nginx
events {
    worker_connections 2048;  # Increase for more connections
}
```

### Keepalive Connections

For better backend connection pooling:

```nginx
upstream backend {
    server backend:8000;
    keepalive 64;  # Increase pool size
}
```

### Buffer Sizes

For large requests/responses:

```nginx
http {
    client_body_buffer_size 128k;
    client_max_body_size 50M;
    proxy_buffer_size 4k;
    proxy_buffers 8 4k;
}
```

## Security Considerations

### Headers

Add security headers in production:

```nginx
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Referrer-Policy "no-referrer-when-downgrade" always;
add_header Content-Security-Policy "default-src 'self'" always;
```

### IP Restrictions

Restrict access to certain paths:

```nginx
location /admin {
    allow 10.0.0.0/8;
    deny all;
    # ... rest of config
}
```

### Basic Authentication

Add basic auth:

```nginx
location /api/ {
    auth_basic "Restricted";
    auth_basic_user_file /etc/nginx/.htpasswd;
    # ... rest of config
}
```

## Monitoring

### Access Logs

View real-time access logs:

```bash
kubectl logs -n hello-minikube -l app=nginx -f | grep -v "/health"
```

### Metrics

For Prometheus integration, add nginx-prometheus-exporter as a sidecar.

## Troubleshooting

### 502 Bad Gateway

- Check if backend/frontend pods are running
- Verify service names and ports
- Check backend health: `kubectl port-forward svc/backend 8000:8000`

### 504 Gateway Timeout

- Increase timeout values in nginx.conf:
  ```nginx
  proxy_read_timeout 300s;
  proxy_connect_timeout 75s;
  ```

### Configuration Syntax Error

Test configuration before deploying:

```bash
docker run --rm -v $(pwd)/nginx.conf:/etc/nginx/nginx.conf:ro nginx:1.25-alpine nginx -t
```

## Best Practices

1. **Always test config changes** locally before deploying
2. **Use ConfigMaps** for configuration in Kubernetes
3. **Run as non-root user** for security
4. **Enable gzip compression** for better performance
5. **Set appropriate timeouts** based on your application
6. **Monitor logs** for errors and performance issues
7. **Scale nginx replicas** for high availability
8. **Use health checks** for automatic recovery

## References

- [Nginx Documentation](https://nginx.org/en/docs/)
- [Nginx Best Practices](https://www.nginx.com/blog/nginx-caching-guide/)
- [Kubernetes Service Documentation](https://kubernetes.io/docs/concepts/services-networking/service/)

