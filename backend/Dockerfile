# syntax=docker/dockerfile:1
# ---- build: AOT-compile to a single native binary ----
FROM dart:3.14 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get
COPY . .
RUN dart pub get --offline \
 && mkdir -p build \
 && dart compile exe bin/server.dart -o build/server \
 && dart compile exe bin/admin.dart -o build/admin

# ---- runtime: minimal image (~10 MB), no shell, non-root ----
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/build/server /app/build/admin /app/
COPY --from=build /app/seed /app/seed
WORKDIR /app
USER 65534:65534
EXPOSE 8080
ENTRYPOINT ["/app/server"]
