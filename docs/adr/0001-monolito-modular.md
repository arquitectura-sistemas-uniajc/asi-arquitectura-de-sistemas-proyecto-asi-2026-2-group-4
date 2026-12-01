
# ADR-0001 – Monolito modular en lugar de microservicios

**Estado:** Aceptado  
**Fecha:** 01/12/2026

## Contexto

ReservaYA es un aplicativo de reserva de canchas y espacios deportivos que requiere gestionar consultas de disponibilidad, registros de reservas y almacenamiento de información.

El proyecto cuenta con un presupuesto limitado y necesita una arquitectura sencilla de desplegar y mantener durante las actividades académicas.

## Decisión

Utilizar una arquitectura monolítica con separación lógica de responsabilidades en la API, desarrollada con Node.js y Express.

El sistema se organiza en tres servicios: un proxy Nginx, una API y una base de datos PostgreSQL, administrados mediante Docker Compose.

Las funcionalidades del backend se mantienen dentro de una única aplicación.

## Alternativas descartadas

- Microservicios: requieren mayor cantidad de servicios, comunicaciones distribuidas y complejidad operativa.
- Arquitectura serverless: requiere adaptar el aplicativo a servicios administrados y modificar el modelo de despliegue proporcionado.

## Criterio de decisión

- RNF-01: tiempo de respuesta p95 menor o igual a 500 ms.
- RNF-05: presupuesto máximo de 40 USD mensuales.
- RNF-07: tiempo de despliegue menor o igual a 10 minutos.

## Consecuencias

Se reduce la complejidad del despliegue, el mantenimiento y la administración de la infraestructura.

Como desventaja, las funcionalidades del backend no pueden escalar ni desplegarse de manera completamente independiente.

## Reversión

Se reconsiderará esta decisión si las pruebas de carga superan repetidamente el umbral de 500 ms y se identifica que alguna funcionalidad requiere escalar de manera independiente, siempre que exista presupuesto suficiente.
