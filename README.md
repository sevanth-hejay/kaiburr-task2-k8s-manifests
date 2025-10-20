
---

#  Kaiburr Task 2 – Deploy Spring Boot Application on Kubernetes

###  Overview

This task deploys the **Spring Boot REST API** (from Kaiburr Task 1) inside a **Docker container**, and manages it with **Kubernetes manifests**.
The API connects to a **MongoDB database** and exposes endpoints for basic CRUD operations on tasks.

---

##  Architecture

```
+-----------------------+
|     Kubernetes        |
|   +---------------+   |
|   | MongoDB Pod   | <------ Persistent Volume (optional)
|   +---------------+   |
|   +---------------+   |
|   | Tasks API Pod | ---> Exposed via NodePort Service
|   +---------------+   |
+-----------------------+
```

---

##  Technologies Used

| Component                                  | Purpose                    |
| ------------------------------------------ | -------------------------- |
| **Java 17 + Spring Boot**                  | REST API backend           |
| **MongoDB**                                | NoSQL database             |
| **Docker**                                 | Containerization           |
| **Kubernetes (Minikube / Docker Desktop)** | Deployment & orchestration |
| **kubectl**                                | Cluster management         |

---

##  Project Structure

```
kaiburr-task2-k8s-manifests/
│
├── deployment.yaml
├── service.yaml
├── mongo-deployment.yaml
├── mongo-service.yaml
├── Dockerfile
├── docker-compose.yml
└── README.md
```

> The Spring Boot project folder from Task 1 (`kaiburr-task1-java-tasks-api/`) should be in the same directory.

---

##  Prerequisites

✅ Installed and running:

* **Docker Desktop** or **Minikube**
* **kubectl**
* **Maven**
* **Java 17**

✅ You must have **built Task 1 JAR** first:

```bash
cd ../kaiburr-task1-java-tasks-api
mvn clean package
```

This creates:

```
target/kaiburr-task1-java-tasks-api-1.0.0.jar
```

---

##  Step 1: Build Docker Image

From inside the **task2 folder**:

```bash
cd ../kaiburr-task2-k8s-manifests
docker build -t tasks-api:1.0 .
```

Verify:

```bash
docker images
```

---

##  Step 2: Apply Kubernetes Manifests

Start your cluster:

```bash
minikube start
```

Deploy MongoDB:

```bash
kubectl apply -f mongo-deployment.yaml
kubectl apply -f mongo-service.yaml
```

Deploy the Tasks API:

```bash
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
```

Check all resources:

```bash
kubectl get all
```

---

##  Step 3: Access the Application

Find the exposed NodePort:

```bash
kubectl get svc
```

Example output:

```
tasks-api-service   NodePort   10.98.45.17   <none>   8080:30007/TCP
```

Now access the app in your browser or Postman:

```
http://localhost:30007/tasks
```

---

##  Test with Postman

| Method | Endpoint      | Description     |
| ------ | ------------- | --------------- |
| GET    | `/tasks`      | Get all tasks   |
| POST   | `/tasks`      | Create new task |
| GET    | `/tasks/{id}` | Get task by ID  |

Example POST body:

```json
{
  "title": "Deploy to K8s",
  "description": "Run Spring Boot in Kubernetes",
  "completed": false
}
```

---

##  Step 4: Clean Up

To stop and delete all deployments:

```bash
kubectl delete -f .
```

If using Minikube:

```bash
minikube stop
```

---

## Dockerfile (for reference)

```dockerfile
FROM eclipse-temurin:17-jdk-alpine
WORKDIR /app
COPY ../kaiburr-task1-java-tasks-api/target/kaiburr-task1-java-tasks-api-1.0.0.jar tasks-api.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "tasks-api.jar"]
```

---

##  Example Kubernetes YAMLs

### `mongo-deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mongo
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mongo
  template:
    metadata:
      labels:
        app: mongo
    spec:
      containers:
        - name: mongo
          image: mongo:6.0
          ports:
            - containerPort: 27017
```

### `mongo-service.yaml`

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mongo
spec:
  selector:
    app: mongo
  ports:
    - port: 27017
      targetPort: 27017
```

### `deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tasks-api
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tasks-api
  template:
    metadata:
      labels:
        app: tasks-api
    spec:
      containers:
        - name: tasks-api
          image: tasks-api:1.0
          ports:
            - containerPort: 8080
          env:
            - name: SPRING_DATA_MONGODB_HOST
              value: mongo
```

### `service.yaml`

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tasks-api-service
spec:
  selector:
    app: tasks-api
  ports:
    - port: 8080
      targetPort: 8080
      nodePort: 30007
  type: NodePort
```

---

## 🧾 Output Example

**GET /tasks**

```json
[
  {
    "id": "6714edb5123",
    "title": "Deploy to Kubernetes",
    "description": "Spring Boot App running inside cluster",
    "completed": false
  }
]
```

---

##  Author

**Sevanth Hejay T Nayak**
MCA B Section – Kaiburr Internship
🚀 Task 2 | Spring Boot + Docker + Kubernetes

---

Would you like me to include **exact Postman test collection JSON** (so you can directly import and test all APIs)?
