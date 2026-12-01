
# ADR-0003 – Instancia única con estrategia de recuperación frente a alta disponibilidad

**Estado:** Aceptado  
**Fecha:** 01/12/2026

## Contexto

ReservaYA requiere mantener disponible el servicio de reservas durante el horario operativo del complejo deportivo, comprendido entre las 6:00 a. m. y las 10:00 p. m.

Sin embargo, implementar una infraestructura redundante incrementaría los costos y la complejidad administrativa del proyecto.

El reto consiste en establecer un equilibrio entre disponibilidad, recuperación y costo.

## Decisión

Desplegar ReservaYA en una única instancia EC2 de tipo t3.micro, ubicada en la región Ohio (us-east-2), utilizando Ubuntu Server 24.04 LTS y Docker Compose.

La infraestructura utiliza un volumen EBS de 10 GiB y un volumen persistente de Docker para conservar los datos de PostgreSQL.

Los contenedores cuentan con una política de reinicio unless-stopped. La API y la base de datos también disponen de comprobaciones de salud.

Como estrategia de recuperación, se propone realizar respaldos diarios de PostgreSQL y conservarlos fuera de la instancia.

El procedimiento de respaldo y restauración deberá implementarse y verificarse para garantizar los objetivos de recuperación establecidos.

## Alternativas descartadas

- Alta disponibilidad con múltiples instancias EC2 y un balanceador de carga: incrementa los costos y la complejidad del despliegue.
- Amazon RDS con configuración Multi-AZ: aumenta el costo de infraestructura y requiere administrar servicios adicionales.
- Instancia única sin estrategia de respaldo: implica un mayor riesgo de pérdida de información ante fallos del almacenamiento.

## Criterio de decisión

- RNF-02: disponibilidad mínima del 99 % durante el horario operativo.
- RNF-05: presupuesto máximo de 40 USD mensuales.
- RNF-06: RTO menor o igual a 30 minutos y RPO menor o igual a 24 horas.
- RNF-08: conservación del 100 % de los registros después de un reinicio normal de los servicios.

## Consecuencias

La arquitectura reduce el costo y facilita la administración del entorno académico.

Los datos pueden mantenerse durante reinicios normales de los contenedores y de la instancia, siempre que se conserve el almacenamiento persistente.

Como desventaja, la instancia EC2 representa un punto único de fallo. Una interrupción del servidor puede dejar temporalmente fuera de servicio todo el aplicativo.

El reinicio automático de los contenedores no equivale a una arquitectura de alta disponibilidad.

## Validación

Se comprobó el funcionamiento del aplicativo después de detener y volver a iniciar la instancia EC2.

Esta prueba permite verificar la recuperación del servicio ante un apagado normal, pero no demuestra por sí sola el cumplimiento del RTO y RPO ante una pérdida total del servidor.

La prueba de respaldo y restauración queda pendiente de ejecución.

## Reversión

Se reconsiderará esta arquitectura si la disponibilidad durante el horario operativo es inferior al 99 %, si el tiempo de recuperación supera los 30 minutos o si el proyecto requiere operación permanente con tolerancia a fallos.

En ese escenario, se evaluará una infraestructura redundante distribuida en múltiples zonas de disponibilidad, considerando el presupuesto disponible.
