
# Plan de red – ReservaYA

## 1. Objetivo

Garantizar el acceso público al aplicativo ReservaYA mediante Nginx, manteniendo la API y la base de datos aisladas de Internet mediante grupos de seguridad y redes internas de Docker.

## 2. Infraestructura de red

| Recurso | Configuración |
|---|---|
| Región | Ohio (us-east-2) |
| Zona de disponibilidad | us-east-2a |
| VPC | reservaya-vpc |
| CIDR de la VPC | 10.0.0.0/16 |
| Subred pública | 10.0.0.0/20 |
| Subred privada | 10.0.128.0/20 |
| Internet Gateway | reservaya-igw |
| Grupo de seguridad | reservaya-sg |
| Instancia EC2 | reservaya-ec2 |
| IP privada de EC2 | 10.0.1.149 |
| NAT Gateway | No implementado |

La instancia EC2 se encuentra en la subred pública. La subred privada permanece disponible para futuras ampliaciones del sistema.

## 3. Diagrama de red

![Diagrama de red ReservaYA](red.png)

## 4. Tablas de enrutamiento

| Tabla | Destino | Objetivo |
|---|---|---|
| reservaya-rtb-public | 10.0.0.0/16 | Local |
| reservaya-rtb-public | 0.0.0.0/0 | Internet Gateway |
| reservaya-rtb-private1-us-east-2a | 10.0.0.0/16 | Local |
| Tabla principal | 10.0.0.0/16 | Local |

La tabla pública permite la comunicación con Internet mediante el Internet Gateway. La tabla privada únicamente permite comunicaciones mediante la ruta local de la VPC.

## 5. Reglas del grupo de seguridad

### Reglas de entrada

| Origen | Destino | Protocolo | Puerto | Justificación |
|---|---|---|---|---|
| 0.0.0.0/0 | EC2 | TCP/HTTP | 80 | Permitir el acceso público al aplicativo mediante Nginx. |
| IP autorizada /32 | EC2 | TCP/SSH | 22 | Permitir la administración remota desde una dirección IP autorizada. |

Los puertos 3000 y 5432 no tienen reglas de entrada, evitando el acceso directo desde Internet.

### Reglas de salida

| Origen | Destino | Protocolo | Puerto | Justificación |
|---|---|---|---|---|
| EC2 | 0.0.0.0/0 | Todos | Todos | Permitir la descarga de imágenes Docker, dependencias y actualizaciones del servidor. |

## 6. Segmentación interna de Docker

| Red | Servicios conectados |
|---|---|
| publica | proxy |
| aplicacion | proxy y api |
| datos | api y db |

La segmentación permite separar las comunicaciones entre los servicios. Nginx es el único contenedor que publica un puerto en la instancia EC2.

## 7. Comunicaciones permitidas

| Origen | Destino | Protocolo | Puerto | Justificación |
|---|---|---|---|---|
| Navegador | Nginx | HTTP | 80 | Acceso a la interfaz web. |
| Administrador TI | EC2 | SSH | 22 | Administración del servidor. |
| Nginx | API | HTTP/JSON | 3000 | Procesamiento de consultas y reservas. |
| API | PostgreSQL | TCP/PostgreSQL | 5432 | Consulta y almacenamiento de datos. |

La API y PostgreSQL no publican sus puertos en el servidor, por lo que las comunicaciones se realizan mediante las redes internas de Docker.

## 8. Pruebas de aislamiento

| Prueba | Resultado |
|---|---|
| Acceso al aplicativo web | Correcto |
| GET /api/health | HTTP 200 |
| Acceso externo al puerto 3000 | Connection timed out |
| Acceso externo al puerto 5432 | TcpTestSucceeded: False |

Las pruebas realizadas desde un equipo externo permiten comprobar que el aplicativo es accesible mediante el proxy y que los servicios internos no están expuestos directamente a Internet.

## 9. Justificación de la arquitectura

Se seleccionó una arquitectura de instancia única para reducir los costos y la complejidad administrativa del despliegue académico.

La utilización de redes internas de Docker permite aislar los servicios sin incorporar NAT Gateway, Amazon RDS ni balanceadores de carga.

Esta decisión está relacionada con los requerimientos RNF-04 de seguridad y RNF-05 de costo.

Como limitación, la instancia EC2 constituye un punto único de fallo y no proporciona alta disponibilidad entre diferentes zonas.

## 10. Evidencias

- [Mapa de recursos AWS](../despliegue/resource-map.png)
- [Grupo de seguridad](../despliegue/security-group.png)
- [Contenedores en ejecución](../despliegue/compose-ps.png)
- [Prueba de disponibilidad](../despliegue/prueba-health.png)
- [Aislamiento de la API](../despliegue/prueba-3000.png)
- [Aislamiento de PostgreSQL](../despliegue/prueba-5432.png)
