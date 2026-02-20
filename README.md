# CRUD Terraform + Tekton

Este repositório é um exemplo simples combinando:

- **Terraform** (inclui um exemplo local e módulos/dirs para deploy em Kubernetes)
- **Tekton Pipelines** (pipelines e tasks para build Node/React e execução do Terraform)
- **Backend Node.js (Express)** em `backend/`
- **Frontend React (Vite)** em `frontend/`

A intenção é demonstrar um fluxo CI/CD (Tekton) que:

- clona o repositório
- executa `npm install` + `npm run build`
- executa `terraform init` + `terraform apply`

## Estrutura do projeto

- `main.tf`
  - Exemplo mínimo de Terraform usando o provider `local` para gerar/atualizar o arquivo `ola_mundo.txt`.
- `backend/`
  - API Express na porta `3001`.
  - Endpoints:
    - `GET /` → `{ "message": "Hello from Backend!" }`
    - `GET /api/data` → `{ "data": ["Item 1", "Item 2", "Item 3"] }`
- `frontend/`
  - App React + Vite.
- `terraform/backend-app/`
  - Terraform para criar `Deployment` e `Service` do backend no Kubernetes.
- `terraform/react-app/`
  - Terraform para criar `Deployment` e `Service` do frontend no Kubernetes.
- `tekton/`
  - `task-npm-build.yaml` → task genérica: `npm install` + `npm run build`.
  - `task-terraform.yaml` → task genérica: `terraform init` + `terraform <args>`.
  - `pipeline-backend.yaml` → pipeline: git-clone → npm-build (backend) → terraform apply (backend-app).
  - `pipeline-react.yaml` → pipeline: git-clone → npm-build (frontend) → terraform apply (react-app).

## Pré-requisitos

- **Terraform** instalado (para rodar localmente)
- **Node.js 18+** e **npm** (para rodar localmente)
- (Opcional) **Docker** (para buildar as imagens)
- (Opcional) Cluster **Kubernetes** + **kubectl**
- (Opcional) **Tekton Pipelines** instalado no cluster
  - As pipelines referenciam a task `git-clone` (geralmente fornecida pelo catálogo do Tekton).

## Como rodar o Terraform local (exemplo `main.tf`)

Na raiz do repositório:

```bash
terraform init
terraform plan
terraform apply
```

Isso cria/atualiza o arquivo `ola_mundo.txt` com um timestamp.

Para remover o estado gerado:

```bash
terraform destroy
```

## Como rodar o backend localmente

```bash
cd backend
npm install
npm run start
```

A API sobe em `http://localhost:3001`.

## Como rodar o frontend localmente

```bash
cd frontend
npm install
npm run dev
```

O Vite informará a URL (geralmente `http://localhost:5173`).

## Docker (opcional)

### Backend (Docker)

```bash
docker build -t backend-app:local ./backend
docker run --rm -p 3001:3001 backend-app:local
```

### Frontend (Docker)

```bash
docker build -t frontend-app:local ./frontend
docker run --rm -p 8080:80 frontend-app:local
```

Acesse `http://localhost:8080`.

## Deploy no Kubernetes via Terraform

Os diretórios `terraform/backend-app` e `terraform/react-app` usam o provider Kubernetes com:

- `config_path = "~/.kube/config"`

Garanta que sua máquina (ou o runner do Tekton) tenha acesso ao `kubeconfig` e permissões no cluster.

### Backend (Kubernetes)

```bash
cd terraform/backend-app
terraform init
terraform apply -auto-approve
```

### Frontend (Kubernetes)

```bash
cd terraform/react-app
terraform init
terraform apply -auto-approve
```

Observações:

- As imagens estão hardcoded como `seu-registry/backend-app:latest` e `seu-registry/frontend-app:latest`.
  - Para um fluxo real, você deve publicar as imagens em um registry e parametrizar essas referências (por variável Terraform ou substituição no pipeline).
- O `Service` do frontend está como `LoadBalancer` (pode exigir cloud provider). Em clusters locais, considere ajustar para `ClusterIP` + Ingress.

## Tekton Pipelines

Os manifests estão em `tekton/`.

1. Aplicar as Tasks:

```bash
kubectl apply -f tekton/task-npm-build.yaml
kubectl apply -f tekton/task-terraform.yaml
```

1. Aplicar as Pipelines:

```bash
kubectl apply -f tekton/pipeline-backend.yaml
kubectl apply -f tekton/pipeline-react.yaml
```

1. Executar (exemplo via `tkn`, se você usar o Tekton CLI):

### Backend (Tekton)

```bash
tkn pipeline start backend-pipeline \
  -p repo-url=<URL_DO_SEU_REPO> \
  -p git-revision=main \
  -w name=shared-workspace,volumeClaimTemplateFile=<PVC_TEMPLATE.yaml>
```

### Frontend (Tekton)

```bash
tkn pipeline start react-pipeline \
  -p repo-url=<URL_DO_SEU_REPO> \
  -p git-revision=main \
  -w name=shared-workspace,volumeClaimTemplateFile=<PVC_TEMPLATE.yaml>
```

Notas importantes:

- As pipelines referenciam a Task `git-clone`. Se ela não existir no seu cluster, instale-a (Tekton Catalog) ou ajuste para sua Task de clone.
- Você precisa fornecer um `Workspace` válido (`PVC`, `emptyDir`, etc.). O exemplo acima usa `volumeClaimTemplateFile`.

## Limpeza

- Para remover recursos criados pelo Terraform em Kubernetes:

```bash
cd terraform/backend-app && terraform destroy -auto-approve
cd terraform/react-app && terraform destroy -auto-approve
```

## Troubleshooting

- **Erro de credenciais Kubernetes**: verifique seu `~/.kube/config` e permissões (RBAC).
- **Service do tipo LoadBalancer sem EXTERNAL-IP**: em cluster local, use Ingress ou altere para `ClusterIP`.
- **Tekton sem git-clone**: instale a task `git-clone` do catálogo ou ajuste a pipeline.
