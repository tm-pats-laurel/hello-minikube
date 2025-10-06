.PHONY: help
.DEFAULT_GOAL := help

# Variables
NAMESPACE := hello-minikube
MINIKUBE_CPUS := 4
MINIKUBE_MEMORY := 8192
MINIKUBE_DISK := 20g

##@ General

help: ## Display this help message
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Minikube Setup

minikube-start: ## Start Minikube cluster
	@echo "🚀 Starting Minikube..."
	minikube start --cpus=$(MINIKUBE_CPUS) --memory=$(MINIKUBE_MEMORY) --disk-size=$(MINIKUBE_DISK)
	@echo "✅ Minikube started successfully"

minikube-stop: ## Stop Minikube cluster
	@echo "🛑 Stopping Minikube..."
	minikube stop
	@echo "✅ Minikube stopped"

minikube-delete: ## Delete Minikube cluster
	@echo "🗑️  Deleting Minikube cluster..."
	minikube delete
	@echo "✅ Minikube cluster deleted"

minikube-status: ## Show Minikube status
	@minikube status

minikube-dashboard: ## Open Kubernetes dashboard
	@echo "🌐 Opening Kubernetes dashboard..."
	minikube dashboard

minikube-ip: ## Show Minikube IP address
	@echo "Minikube IP: $$(minikube ip)"

##@ Docker Images

docker-env: ## Configure shell to use Minikube's Docker daemon
	@echo "🔧 Configuring Docker environment..."
	@echo "Run the following command in your shell:"
	@echo "  eval \$$(minikube docker-env)"

build-images: ## Build all Docker images in Minikube
	@echo "🏗️  Building Docker images..."
	@eval $$(minikube docker-env) && \
		docker build -f backend/Dockerfile.prod -t hello-minikube-backend:latest backend && \
		docker build -f frontend/Dockerfile.prod -t hello-minikube-frontend:latest frontend && \
		docker build -t hello-minikube-nginx:latest nginx
	@echo "✅ Images built successfully"

list-images: ## List built images
	@eval $$(minikube docker-env) && docker images | grep hello-minikube

##@ Deployment

deploy: ## Deploy all services to Kubernetes
	@echo "🚀 Deploying to Kubernetes..."
	@./k8s/scripts/deploy.sh
	@echo "✅ Deployment complete"

deploy-all: minikube-start build-images deploy ## Complete setup: start minikube, build images, deploy
	@echo "🎉 Full deployment complete!"
	@make access-info

apply-namespace: ## Apply namespace
	kubectl apply -f k8s/namespace.yaml

apply-config: ## Apply ConfigMap and Secret
	kubectl apply -f k8s/configmap.yaml
	kubectl apply -f k8s/secret.yaml

apply-postgres: ## Deploy PostgreSQL
	kubectl apply -f k8s/postgres-pvc.yaml
	kubectl apply -f k8s/postgres-deployment.yaml

apply-backend: ## Deploy backend
	kubectl apply -f k8s/backend-deployment.yaml

apply-frontend: ## Deploy frontend
	kubectl apply -f k8s/frontend-deployment.yaml

apply-nginx: ## Deploy nginx
	kubectl apply -f k8s/nginx-deployment.yaml

##@ Management

restart-all: ## Restart all deployments
	@echo "🔄 Restarting all deployments..."
	kubectl rollout restart deployment -n $(NAMESPACE) --all

restart-backend: ## Restart backend deployment
	kubectl rollout restart deployment/backend -n $(NAMESPACE)

restart-frontend: ## Restart frontend deployment
	kubectl rollout restart deployment/frontend -n $(NAMESPACE)

restart-nginx: ## Restart nginx deployment
	kubectl rollout restart deployment/nginx -n $(NAMESPACE)

restart-postgres: ## Restart postgres deployment
	kubectl rollout restart deployment/postgres -n $(NAMESPACE)

scale-backend: ## Scale backend (usage: make scale-backend REPLICAS=3)
	kubectl scale deployment backend -n $(NAMESPACE) --replicas=$(or $(REPLICAS),2)

scale-frontend: ## Scale frontend (usage: make scale-frontend REPLICAS=3)
	kubectl scale deployment frontend -n $(NAMESPACE) --replicas=$(or $(REPLICAS),2)

scale-nginx: ## Scale nginx (usage: make scale-nginx REPLICAS=3)
	kubectl scale deployment nginx -n $(NAMESPACE) --replicas=$(or $(REPLICAS),2)

##@ Status & Monitoring

status: ## Show deployment status
	@./k8s/scripts/status.sh

pods: ## List all pods
	kubectl get pods -n $(NAMESPACE)

services: ## List all services
	kubectl get services -n $(NAMESPACE)

deployments: ## List all deployments
	kubectl get deployments -n $(NAMESPACE)

all-resources: ## Show all resources
	kubectl get all -n $(NAMESPACE)

describe-pod: ## Describe a pod (usage: make describe-pod POD=pod-name)
	kubectl describe pod $(POD) -n $(NAMESPACE)

top-pods: ## Show pod resource usage
	kubectl top pods -n $(NAMESPACE)

top-nodes: ## Show node resource usage
	kubectl top nodes

##@ Logs

logs-backend: ## Tail backend logs
	kubectl logs -n $(NAMESPACE) -l app=backend -f --tail=100

logs-frontend: ## Tail frontend logs
	kubectl logs -n $(NAMESPACE) -l app=frontend -f --tail=100

logs-nginx: ## Tail nginx logs
	kubectl logs -n $(NAMESPACE) -l app=nginx -f --tail=100

logs-postgres: ## Tail postgres logs
	kubectl logs -n $(NAMESPACE) -l app=postgres -f --tail=100

logs-all: ## Show logs from all pods
	kubectl logs -n $(NAMESPACE) --all-containers=true -f --tail=50

##@ Access

access-info: ## Show access information
	@echo ""
	@echo "🌐 Access Information:"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "Minikube IP: $$(minikube ip)"
	@echo ""
	@echo "📱 Application URLs:"
	@echo "  Application:  http://$$(minikube ip):30080"
	@echo "  API Docs:     http://$$(minikube ip):30080/docs"
	@echo "  API:          http://$$(minikube ip):30080/api/"
	@echo ""
	@echo "Or use:"
	@echo "  make port-forward"
	@echo "  Then visit: http://localhost:8080"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

port-forward: ## Port forward nginx to localhost:8080
	@echo "🔌 Port forwarding nginx to localhost:8080..."
	@echo "Visit: http://localhost:8080"
	@echo "API Docs: http://localhost:8080/docs"
	kubectl port-forward -n $(NAMESPACE) svc/nginx 8080:80

port-forward-backend: ## Port forward backend to localhost:8000
	@echo "🔌 Port forwarding backend to localhost:8000..."
	kubectl port-forward -n $(NAMESPACE) svc/backend 8000:8000

port-forward-frontend: ## Port forward frontend to localhost:3000
	@echo "🔌 Port forwarding frontend to localhost:3000..."
	kubectl port-forward -n $(NAMESPACE) svc/frontend 3000:3000

port-forward-postgres: ## Port forward postgres to localhost:5432
	@echo "🔌 Port forwarding postgres to localhost:5432..."
	kubectl port-forward -n $(NAMESPACE) svc/postgres 5432:5432

service-url: ## Get nginx service URL (opens browser on some systems)
	minikube service -n $(NAMESPACE) nginx

##@ Database

db-shell: ## Open postgres shell
	@echo "🐘 Opening PostgreSQL shell..."
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=postgres -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -it -n $(NAMESPACE) $$POD -- psql -U appuser -d appdb

db-backup: ## Backup database (usage: make db-backup FILE=backup.sql)
	@echo "💾 Backing up database..."
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=postgres -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -n $(NAMESPACE) $$POD -- pg_dump -U appuser appdb > $(or $(FILE),backup-$$(date +%Y%m%d-%H%M%S).sql)
	@echo "✅ Database backed up to $(or $(FILE),backup.sql)"

db-restore: ## Restore database (usage: make db-restore FILE=backup.sql)
	@echo "📥 Restoring database..."
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=postgres -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -i -n $(NAMESPACE) $$POD -- psql -U appuser -d appdb < $(FILE)
	@echo "✅ Database restored from $(FILE)"

##@ Debugging

shell-backend: ## Open shell in backend pod
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=backend -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -it -n $(NAMESPACE) $$POD -- /bin/sh

shell-frontend: ## Open shell in frontend pod
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=frontend -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -it -n $(NAMESPACE) $$POD -- /bin/sh

shell-nginx: ## Open shell in nginx pod
	@POD=$$(kubectl get pods -n $(NAMESPACE) -l app=nginx -o jsonpath='{.items[0].metadata.name}') && \
	kubectl exec -it -n $(NAMESPACE) $$POD -- /bin/sh

events: ## Show recent events
	kubectl get events -n $(NAMESPACE) --sort-by='.lastTimestamp'

describe-backend: ## Describe backend resources
	kubectl describe deployment backend -n $(NAMESPACE)
	kubectl describe svc backend -n $(NAMESPACE)

describe-frontend: ## Describe frontend resources
	kubectl describe deployment frontend -n $(NAMESPACE)
	kubectl describe svc frontend -n $(NAMESPACE)

describe-nginx: ## Describe nginx resources
	kubectl describe deployment nginx -n $(NAMESPACE)
	kubectl describe svc nginx -n $(NAMESPACE)

##@ Cleanup

clean: ## Delete all resources in namespace
	@./k8s/scripts/cleanup.sh

clean-images: ## Remove built images
	@echo "🗑️  Removing Docker images..."
	@eval $$(minikube docker-env) && \
		docker rmi hello-minikube-backend:latest hello-minikube-frontend:latest hello-minikube-nginx:latest || true

clean-all: clean minikube-delete ## Clean everything including Minikube cluster
	@echo "✨ All cleaned up!"

##@ Development

dev: deploy-all access-info ## Quick development setup (alias for deploy-all)

rebuild: ## Rebuild images and restart deployments
	@echo "🔨 Rebuilding and restarting..."
	@make build-images
	@make restart-all
	@echo "✅ Rebuild complete"

watch-pods: ## Watch pods in real-time
	watch -n 2 kubectl get pods -n $(NAMESPACE)

watch-all: ## Watch all resources in real-time
	watch -n 2 kubectl get all -n $(NAMESPACE)

##@ Testing

test-backend: ## Test backend health endpoint
	@echo "🧪 Testing backend..."
	@kubectl port-forward -n $(NAMESPACE) svc/backend 8000:8000 & \
	PID=$$!; \
	sleep 2; \
	curl -f http://localhost:8000/health && echo " ✅ Backend healthy" || echo " ❌ Backend unhealthy"; \
	kill $$PID

test-nginx: ## Test nginx health endpoint
	@echo "🧪 Testing nginx..."
	@kubectl port-forward -n $(NAMESPACE) svc/nginx 8080:80 & \
	PID=$$!; \
	sleep 2; \
	curl -f http://localhost:8080/health && echo " ✅ Nginx healthy" || echo " ❌ Nginx unhealthy"; \
	kill $$PID

test-all: ## Run all health tests
	@make test-backend
	@make test-nginx

##@ Utilities

context: ## Show current kubectl context
	@kubectl config current-context

switch-context: ## Switch kubectl context to minikube
	kubectl config use-context minikube

get-token: ## Get service account token (if needed)
	@kubectl -n $(NAMESPACE) get secret $$(kubectl -n $(NAMESPACE) get sa default -o jsonpath='{.secrets[0].name}') -o jsonpath='{.data.token}' | base64 --decode

version: ## Show versions
	@echo "Minikube version:"
	@minikube version
	@echo ""
	@echo "Kubectl version:"
	@kubectl version --short
	@echo ""
	@echo "Docker version:"
	@docker --version

