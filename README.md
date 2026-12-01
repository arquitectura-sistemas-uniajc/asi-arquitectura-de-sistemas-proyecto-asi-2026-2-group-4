
# ReservaYA

ReservaYA es un aplicativo web diseñado para gestionar la reserva de canchas y espacios deportivos, permitiendo consultar la disponibilidad de turnos y registrar reservas.

El sistema utiliza una arquitectura de instancia única desplegada en AWS, priorizando la seguridad, la integridad de los datos, la facilidad de despliegue y la reducción de costos de infraestructura.

## Información académica

- **Institución:** Institución Universitaria Antonio José Camacho.
- **Programa:** Ingeniería en Sistemas.
- **Asignatura:** Arquitectura de Sistemas Computacionales.
- **Grupo de proyecto:** 7.
- **Entrega:** Hito 1.
- **Periodo académico:** 2026-2.

## Integrantes

| Nombre | Usuario de GitHub |
|---|---|
| Gabriel Téllez Bedón | [GavDevOso](https://github.com/GavDevOso) |
| Heimar David Rivas | [davidrivas2000](https://github.com/davidrivas2000) |
| Kevin Alejandro Daza | [Kevin030106](https://github.com/Kevin030106) |

## Tecnologías utilizadas

| Componente | Tecnología |
|---|---|
| Frontend | HTML, CSS y JavaScript |
| Backend | Node.js y Express |
| Base de datos | PostgreSQL 17 |
| Proxy inverso | Nginx 1.27 |
| Contenedores | Docker y Docker Compose |
| Infraestructura | Amazon Web Services |
| Sistema operativo del servidor | Ubuntu Server 24.04 LTS |
| Control de versiones | Git y GitHub |
| Modelado de arquitectura | C4 y Draw.io |

## Arquitectura del sistema

ReservaYA se encuentra conformado por tres servicios principales:

- **Proxy:** Nginx proporciona acceso a la interfaz web y redirige las solicitudes hacia la API.
- **API:** Node.js y Express procesan las consultas de disponibilidad y las operaciones de reserva.
- **Base de datos:** PostgreSQL almacena los espacios deportivos, la disponibilidad y los registros de reservas.

Los servicios se comunican mediante redes internas de Docker. Únicamente el proxy publica un puerto para el acceso externo al aplicativo.

![Diagrama de contenedores](docs/arquitectura/c2-contenedores.png)

## Documentación del proyecto

### Contexto y requerimientos

- [Contexto del proyecto](docs/contexto.md)
- [Requerimientos no funcionales](docs/rnf.md)

### Diagramas de arquitectura

| Diagrama | Archivo editable | Imagen |
|---|---|---|
| C1 - Contexto | [Draw.io](docs/arquitectura/c1-contexto.drawio) | [PNG](docs/arquitectura/c1-contexto.png) |
| C2 - Contenedores | [Draw.io](docs/arquitectura/c2-contenedores.drawio) | [PNG](docs/arquitectura/c2-contenedores.png) |
| C3 - Componentes | [Draw.io](docs/arquitectura/c3-componentes.drawio) | [PNG](docs/arquitectura/c3-componentes.png) |
| Arquitectura de despliegue | [Draw.io](docs/arquitectura/despliegue.drawio) | [PNG](docs/arquitectura/despliegue.png) |
| Plan de red | [Draw.io](docs/arquitectura/red.drawio) | [PNG](docs/arquitectura/red.png) |

- [Plan de red y justificación de reglas de seguridad](docs/arquitectura/red.md)

### Decisiones arquitectónicas (ADR)

| Código | Decisión |
|---|---|
| ADR-0001 | [Monolito modular en lugar de microservicios](docs/adr/0001-monolito-modular.md) |
| ADR-0002 | [Control de concurrencia mediante PostgreSQL](docs/adr/0002-concurrencia-reservas.md) |
| ADR-0003 | [Instancia única con estrategia de recuperación frente a alta disponibilidad](docs/adr/0003-disponibilidad-recuperacion.md) |

### Despliegue en AWS

- [Documentación del despliegue](docs/despliegue.md)
- [Manual de instalación y ejecución](MANUAL.md)
- [Script de instalación automática de Docker](infra/nube/user-data.sh)

## Infraestructura en AWS

| Recurso | Configuración |
|---|---|
| Región | Ohio (us-east-2) |
| Zona de disponibilidad | us-east-2a |
| VPC | reservaya-vpc |
| CIDR de la VPC | 10.0.0.0/16 |
| Subred pública | 10.0.0.0/20 |
| Subred privada | 10.0.128.0/20 |
| Instancia EC2 | t3.micro |
| Almacenamiento | 10 GiB gp3 |
| Grupo de seguridad | reservaya-sg |
| Internet Gateway | reservaya-igw |

![Arquitectura de despliegue](docs/arquitectura/despliegue.png)

## Evidencias del despliegue

| Evidencia | Archivo |
|---|---|
| Mapa de recursos de la VPC | [Ver evidencia](docs/despliegue/resource-map.png) |
| Grupo de seguridad | [Ver evidencia](docs/despliegue/security-group.png) |
| Creación de instancia EC2 | [Ver evidencia](docs/despliegue/ec2-creada.png) |
| Instalación de Docker | [Ver evidencia](docs/despliegue/docker-instalado.png) |
| Contenedores en ejecución | [Ver evidencia](docs/despliegue/compose-ps.png) |
| Aplicativo funcionando | [Ver evidencia](docs/despliegue/aplicativo-web.png) |
| Disponibilidad de la API | [Ver evidencia](docs/despliegue/prueba-health.png) |
| Aislamiento del puerto 3000 | [Ver evidencia](docs/despliegue/prueba-3000.png) |
| Aislamiento del puerto 5432 | [Ver evidencia](docs/despliegue/prueba-5432.png) |
| Costos registrados en AWS | [Ver evidencia](docs/despliegue/billing.png) |
| Prueba de reinicio | [Ver evidencia](docs/despliegue/prueba-reinicio.png) |
| Instancia detenida | [Ver evidencia](docs/despliegue/stopped.png) |

## Resultados de las pruebas

| Prueba | Resultado |
|---|---|
| Acceso público al aplicativo | Correcto |
| GET /api/health | HTTP 200 OK |
| Acceso directo al puerto 3000 | Connection timed out |
| Acceso directo al puerto 5432 | TcpTestSucceeded: False |
| Funcionamiento después del reinicio de EC2 | Correcto |

## Costos de infraestructura

| Concepto | Valor |
|---|---:|
| Presupuesto mensual establecido | 40,00 USD |
| Costo registrado al 01/12/2026 | 0,11 USD |
| Costo mensual académico estimado | 0,95 USD |
| Costo mensual de funcionamiento continuo estimado | 12,04 USD |

La estimación académica considera 10 horas mensuales de ejecución y la conservación del almacenamiento durante todo el mes.

Los valores estimados corresponden al costo base de la infraestructura antes de aplicar créditos promocionales y posibles cargos adicionales.

## Instalación y ejecución

### Requisitos previos

- Git.
- Docker Engine o Docker Desktop.
- Docker Compose.

### Clonar el repositorio

```bash
git clone git@github.com:arquitectura-sistemas-uniajc/asi-arquitectura-de-sistemas-proyecto-asi-2026-2-group-4.git

cd asi-arquitectura-de-sistemas-proyecto-asi-2026-2-group-4
```

### Configurar las variables de entorno

```bash
cp .env.example .env
```

Editar el archivo .env y establecer una contraseña para PostgreSQL.

Para una ejecución local se puede utilizar el puerto 8080. Para el despliegue en AWS se utiliza el puerto 80.

### Construir e iniciar los contenedores

```bash
docker compose up -d --build
```

### Verificar los servicios

```bash
docker compose ps
```

### Acceder al aplicativo

Para la ejecución local con el puerto 8080:

http://localhost:8080

Para el despliegue en AWS, utilizar la dirección IPv4 pública asignada a la instancia EC2.

### Detener los contenedores

```bash
docker compose stop
```

## Seguridad

- El proxy Nginx es el único servicio que publica un puerto.
- La API y PostgreSQL permanecen aislados de conexiones directas desde Internet.
- El acceso SSH está restringido a una dirección IP autorizada.
- Las contraseñas se administran mediante variables de entorno.
- Los archivos .env y las llaves privadas no deben incluirse en el repositorio.

## Estado actual del proyecto

El aplicativo fue desplegado y verificado en AWS. Se realizaron las pruebas de conectividad, aislamiento de servicios y funcionamiento después del reinicio de la instancia.

La instancia EC2 permanece detenida, conservando los recursos necesarios para la sustentación del parcial final.

Las pruebas de carga, disponibilidad prolongada, concurrencia y respaldo y restauración quedan pendientes de validación.

## Proyecto académico

Desarrollado en el marco de la asignatura Arquitectura de Sistemas de la Institución Universitaria Antonio José Camacho, periodo 2026-2.
