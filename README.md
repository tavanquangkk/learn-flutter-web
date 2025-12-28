# Flutter gRPC Web + Quarkus Kotlin Demo

This project demonstrates a Flutter Web application communicating with a Quarkus Kotlin backend using gRPC.

## Prerequisites

- JDK 17+
- Flutter SDK
- Docker (optional, for Envoy Proxy)
- `protoc` (Protocol Buffer Compiler)

## Project Structure

- `backend/`: Quarkus Kotlin gRPC Server
- `frontend/`: Flutter Web gRPC Client
- `protos/`: Shared Protocol Buffer definitions

## Setup & Run

### 1. Backend (Quarkus)

The backend runs on port `9090` (gRPC).

```bash
cd backend
./gradlew quarkusDev
```

### 2. Frontend (Flutter)

The frontend expects a gRPC-Web proxy at `http://localhost:8080`.

```bash
cd frontend
flutter run -d chrome
```

### 3. Envoy Proxy (Required for Web)

Browsers cannot talk directly to standard gRPC servers. You need a proxy to translate gRPC-Web to gRPC.

Create an `envoy.yaml` file:

```yaml
static_resources:
  listeners:
  - name: listener_0
    address:
      socket_address: { address: 0.0.0.0, port_value: 8080 }
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          codec_type: AUTO
          stat_prefix: ingress_http
          route_config:
            name: local_route
            virtual_hosts:
            - name: local_service
              domains: ["*"]
              routes:
              - match: { prefix: "/" }
                route:
                  cluster: greeter_service
                  max_grpc_timeout: 0s
              cors:
                allow_origin_string_match:
                - prefix: "*"
                allow_methods: GET, PUT, DELETE, POST, OPTIONS
                allow_headers: keep-alive,user-agent,cache-control,content-type,content-transfer-encoding,custom-header-1,x-accept-content-transfer-encoding,x-accept-response-streaming,x-user-agent,x-grpc-web,grpc-timeout
                max_age: "1728000"
                expose_headers: custom-header-1,grpc-status,grpc-message
          http_filters:
          - name: envoy.filters.http.grpc_web
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.grpc_web.v3.GrpcWeb
          - name: envoy.filters.http.cors
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.cors.v3.Cors
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: greeter_service
    connect_timeout: 0.25s
    type: LOGICAL_DNS
    http2_protocol_options: {}
    lb_policy: ROUND_ROBIN
    load_assignment:
      cluster_name: greeter_service
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address:
                address: host.docker.internal
                port_value: 9090
```

Run Envoy with Docker:

```bash
docker run -d -v "$(pwd)/envoy.yaml:/etc/envoy/envoy.yaml:ro" \
    -p 8080:8080 --name envoy -p 9901:9901 \
    --add-host host.docker.internal:host-gateway \
    envoyproxy/envoy:v1.29-latest
```

## Regeneration

If you modify `protos/greet.proto`:

1.  **Frontend:**
    ```bash
    cd frontend
    protoc --dart_out=grpc:lib/generated -I ../protos ../protos/greet.proto
    ```
2.  **Backend:**
    ```bash
    cd backend
    ./gradlew clean build
    ```
