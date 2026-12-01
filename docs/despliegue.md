
# Despliegue de ReservaYA en AWS

## 1. Información general

ReservaYA es un aplicativo web orientado a la reserva de canchas y espacios deportivos, desplegado en Amazon Web Services mediante una instancia EC2 y tres servicios administrados con Docker Compose.

El despliegue busca garantizar el acceso público al aplicativo, el aislamiento de los servicios internos y el control de los costos de infraestructura.

| Información | Detalle |
|---|---|
| Proyecto | ReservaYA |
| Institución | Institución Universitaria Antonio José Camacho |
| Asignatura | Arquitectura de Sistemas |
| Fecha de despliegue | 01/12/2026 |
| Región | Ohio (us-east-2) |
| Zona de disponibilidad | us-east-2a |
| Estado final | Instancia detenida |

## 2. Recursos implementados

| Recurso | Configuración |
|---|---|
| VPC | reservaya-vpc |
| ID de VPC | vpc-0c06bc4d1ed5ea6c6 |
| CIDR VPC | 10.0.0.0/16 |
| Subred pública | 10.0.0.0/20 |
| Subred privada | 10.0.128.0/20 |
| Internet Gateway | reservaya-igw |
| Grupo de seguridad | reservaya-sg |
| Instancia EC2 | reservaya-ec2 |
| ID de instancia | i-0bb749cec5a20d66b |
| Tipo de instancia | t3.micro |
| Sistema operativo | Ubuntu Server 24.04 LTS |
| Almacenamiento | 10 GiB gp3 |
| IP privada | 10.0.1.149 |
| IP pública inicial | 3.139.72.36 |
| IP pública después del reinicio | 13.184.110.183 |
| NAT Gateway | No implementado |

Las direcciones IP públicas corresponden a las utilizadas durante las pruebas. Pueden cambiar al iniciar nuevamente la instancia.

## 3. Arquitectura de despliegue

![Arquitectura de despliegue](arquitectura/despliegue.png)

La instancia EC2 se encuentra ubicada en la subred pública de la VPC. Dentro de la instancia se ejecutan tres contenedores correspondientes al proxy, la API y la base de datos.

La subred privada no contiene instancias y se conserva para futuras ampliaciones.

![Mapa de recursos AWS](despliegue/resource-map.png)

## 4. Configuración de seguridad

### Reglas de entrada

| Tipo | Protocolo | Puerto | Origen | Justificación |
|---|---|---|---|---|
| HTTP | TCP | 80 | 0.0.0.0/0 | Permitir el acceso público al aplicativo mediante Nginx. |
| SSH | TCP | 22 | IP autorizada /32 | Permitir la administración remota de la instancia. |

No se configuraron reglas de entrada para los puertos 3000 y 5432.

### Reglas de salida

| Protocolo | Puerto | Destino | Justificación |
|---|---|---|---|
| Todos | Todos | 0.0.0.0/0 | Permitir la descarga de imágenes Docker, dependencias y actualizaciones del servidor. |

![Grupo de seguridad](despliegue/security-group.png)

Para mayor información, consultar el [plan de red](arquitectura/red.md).

## 5. Preparación de la instancia EC2

Se creó una instancia EC2 con Ubuntu Server 24.04 LTS y se utilizó el script de datos de usuario disponible en el repositorio:

[Script de instalación automática](../infra/nube/user-data.sh)

El script instaló Docker Engine y Docker Compose durante el primer arranque de la instancia.

### Versiones verificadas

| Herramienta | Versión o estado |
|---|---|
| Docker Engine | 29.10.1 |
| Docker Compose | v5.8.1 |
| Servicio Docker | Active |
| Cloud-init | Done |
| Errores de instalación | 0 |

![Instancia EC2 creada](despliegue/ec2-creada.png)

![Instalación de Docker](despliegue/docker-instalado.png)

## 6. Despliegue del aplicativo

Los archivos del aplicativo se transfirieron desde el computador local hacia la instancia EC2 mediante SCP, utilizando una conexión autenticada con SSH.

Posteriormente, se creó el archivo .env a partir de .env.example y se configuró la contraseña de PostgreSQL y el puerto público del proxy en 80.

El archivo .env y la llave privada no forman parte del repositorio.

Para construir e iniciar los servicios se ejecutó:

```bash
docker compose up -d --build
```

Para verificar el estado de los contenedores se utilizó:

```bash
docker compose ps
```

### Servicios desplegados

| Servicio | Tecnología | Puerto | Estado durante las pruebas |
|---|---|---|---|
| proxy | Nginx 1.27 Alpine | 80 público | Running |
| api | Node.js / Express | 3000 interno | Healthy |
| db | PostgreSQL 17 Alpine | 5432 interno | Healthy |

![Contenedores en ejecución](despliegue/compose-ps.png)

## 7. Funcionamiento del aplicativo

Se verificó el acceso a ReservaYA desde un navegador externo utilizando la dirección IPv4 pública asignada a la instancia EC2.

El aplicativo presentó correctamente la interfaz web, el catálogo de espacios deportivos, la disponibilidad de turnos y el formulario de reservas.

![ReservaYA funcionando en AWS](despliegue/aplicativo-web.png)

## 8. Pruebas de conectividad y aislamiento

Las pruebas se realizaron desde un computador externo a la instancia EC2.

### Prueba 1. Disponibilidad de la API

Comando ejecutado:

```bash
curl -i http://3.139.72.36/api/health
```

Resultado: HTTP 200 OK.

La API responde correctamente a través del proxy Nginx.

![Prueba de disponibilidad](despliegue/prueba-health.png)

### Prueba 2. Aislamiento del puerto 3000

Comando ejecutado:

```bash
curl --connect-timeout 10 http://3.139.72.36:3000
```

Resultado: Connection timed out after 10006 milliseconds.

Se comprobó que el puerto interno de la API no permite conexiones directas desde el equipo externo.

![Prueba de aislamiento API](despliegue/prueba-3000.png)

### Prueba 3. Aislamiento del puerto 5432

Comando ejecutado desde PowerShell:

```powershell
Test-NetConnection 3.139.72.36 -Port 5432
```

Resultado: TcpTestSucceeded : False.

Se comprobó que PostgreSQL no permite conexiones directas desde el equipo externo.

![Prueba de aislamiento PostgreSQL](despliegue/prueba-5432.png)

### Resumen de resultados

| Prueba | Resultado esperado | Resultado obtenido |
|---|---|---|
| API mediante proxy | HTTP 200 | HTTP 200 |
| Puerto 3000 | Timeout | Timeout |
| Puerto 5432 | False | False |

El aislamiento se consigue mediante dos barreras: el grupo de seguridad de AWS y la ausencia de publicación de los puertos internos en Docker Compose.

Si se elimina únicamente una de estas barreras, la otra continúa limitando el acceso directo. Eliminar ambas expondría los servicios internos y aumentaría el riesgo de seguridad.

Los resultados respaldan el RNF-04 relacionado con el aislamiento de red.

## 9. Costos registrados

El 1 de diciembre de 2026 se consultó AWS Cost Explorer dentro del proyecto GRUPO7-ReservaYA.

| Servicio | Costo registrado |
|---|---:|
| EC2 - Instancias | 0,07 USD |
| VPC | 0,04 USD |
| EC2 - Otros | 0,00 USD |
| Impuestos | 0,00 USD |
| Total | 0,11 USD |

![Costos registrados en AWS](despliegue/billing.png)

Los costos corresponden al consumo registrado del proyecto al momento de la consulta. No representan una factura definitiva ni exclusivamente el consumo de una instancia.

## 10. Estimación mensual de costos

Para el escenario académico se estima un máximo de 10 horas de funcionamiento de la instancia durante el mes, manteniendo el almacenamiento persistente durante todo el periodo.

| Recurso | Tarifa de referencia | Costo mensual estimado |
|---|---|---:|
| EC2 t3.micro | 0,0104 USD/hora | 0,104 USD |
| EBS gp3 de 10 GiB | 0,08 USD/GiB-mes | 0,80 USD |
| IPv4 pública | 0,005 USD/hora | 0,05 USD |
| VPC y subredes básicas | Sin costo directo | 0,00 USD |
| Total estimado | | 0,954 USD |

En un escenario de funcionamiento continuo durante 730 horas mensuales, el costo base estimado sería de 12,04 USD.

### Comparación con el RNF-05

| Concepto | Valor |
|---|---:|
| Presupuesto mensual definido | 40,00 USD |
| Costo mensual académico estimado | 0,95 USD |
| Costo mensual continuo estimado | 12,04 USD |
| Costo acumulado registrado | 0,11 USD |

El costo base estimado se encuentra por debajo del presupuesto establecido en el RNF-05.

La estimación académica también se aproxima al presupuesto de referencia de 1 USD mencionado en el manual original.

Estos valores se calculan antes de aplicar créditos promocionales y no incluyen posibles cargos adicionales por transferencias de datos, excedentes de CPU, respaldos o impuestos.

### Fuentes de precios

- [Precios de Amazon EC2](https://aws.amazon.com/ec2/pricing/on-demand/)
- [Precios de Amazon EBS](https://aws.amazon.com/ebs/pricing/)
- [Precios de Amazon VPC](https://aws.amazon.com/vpc/pricing/)
- [AWS Pricing Calculator](https://calculator.aws/)

## 11. Prueba de reinicio de la instancia

Se detuvo la instancia EC2 y posteriormente se inició nuevamente para verificar la recuperación del servicio.

AWS asignó una nueva dirección IPv4 pública:

13.184.110.183

Se verificó nuevamente el funcionamiento del aplicativo y la disponibilidad de la API mediante la nueva dirección.

![Prueba de reinicio](despliegue/prueba-reinicio.png)

Esta prueba demuestra la recuperación del servicio después de un apagado normal, pero no sustituye una prueba de respaldo y restauración ante la pérdida total del servidor.

## 12. Estado final de la infraestructura

Después de completar las pruebas, la instancia EC2 quedó detenida, conservando la VPC, las subredes, las configuraciones de seguridad y el almacenamiento persistente.

![Instancia detenida](despliegue/stopped.png)

La instancia no fue terminada, debido a que debe utilizarse nuevamente durante la sustentación del parcial final.

Mientras la instancia permanezca detenida no se generan cargos de cómputo, aunque el almacenamiento EBS puede continuar generando costos.

## 13. Conclusiones

El despliegue de ReservaYA permitió comprobar el funcionamiento del aplicativo en AWS mediante una arquitectura de instancia única y servicios segmentados con Docker Compose.

Las pruebas externas demostraron que el acceso al aplicativo se realiza mediante el proxy Nginx, mientras que la API y PostgreSQL permanecen aislados de conexiones directas desde el exterior.

La infraestructura permite reducir los costos y la complejidad del despliegue académico. Sin embargo, presenta un punto único de fallo al utilizar una sola instancia EC2.

Las pruebas de carga, disponibilidad prolongada, concurrencia y respaldo y restauración quedan pendientes de validación para comprobar la totalidad de los requerimientos no funcionales.
