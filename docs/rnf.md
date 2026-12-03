
# Requerimientos no funcionales – ReservaYA

## RNF-01 – Rendimiento

- **Atributo:** Rendimiento.
- **Métrica:** Tiempo de respuesta de la API en el percentil 95 (p95).
- **Umbral:** Menor o igual a 500 milisegundos.
- **Condición de carga:** 20 usuarios concurrentes consultando la disponibilidad de las canchas durante 5 minutos.
- **Verificación:** Ejecutar una prueba de carga sobre el endpoint `/api/items` y comprobar los tiempos de respuesta obtenidos.

## RNF-02 – Disponibilidad

- **Atributo:** Disponibilidad.
- **Métrica:** Porcentaje de tiempo que el aplicativo permanece operativo.
- **Umbral:** Disponibilidad mínima del 99 % durante el horario de atención.
- **Condición de carga:** Operación habitual del complejo deportivo entre las 6:00 a. m. y las 10:00 p. m.
- **Verificación:** Consultar el endpoint `/api/health` cada minuto y calcular el porcentaje de respuestas HTTP 200 durante el periodo operativo de un mes.

## RNF-03 – Concurrencia

- **Atributo:** Integridad y concurrencia.
- **Métrica:** Cantidad de reservas aceptadas por encima de los turnos disponibles.
- **Umbral:** 0 reservas excedentes y 0 valores negativos de disponibilidad.
- **Condición de carga:** 20 solicitudes simultáneas sobre una cancha que dispone de un único turno.
- **Verificación:** Enviar las solicitudes concurrentes al endpoint `/api/registros` y comprobar que solamente una obtiene HTTP 201 y las restantes HTTP 409. Validar los registros en PostgreSQL.

## RNF-04 – Seguridad

- **Atributo:** Seguridad y aislamiento de red.
- **Métrica:** Cantidad de puertos internos accesibles desde Internet.
- **Umbral:** 0 puertos internos expuestos. Los puertos 3000 y 5432 deben permanecer bloqueados.
- **Condición de carga:** Aplicativo desplegado en AWS con los tres contenedores en ejecución.
- **Verificación:** Realizar pruebas externas con curl y Test-NetConnection. Comprobar que únicamente el proxy permite el acceso público al aplicativo y que SSH está restringido a la IP autorizada.


## RNF-05 – Costo

- **Atributo:** Eficiencia económica.
- **Métrica:** Costo mensual estimado de los servicios utilizados en AWS.
- **Umbral:** Máximo 40 USD mensuales.
- **Condición de carga:** Infraestructura académica con una instancia EC2, almacenamiento persistente y ejecución limitada a las actividades de despliegue, pruebas y sustentación.
- **Verificación:** Consultar AWS Billing y AWS Pricing Calculator, comparar los costos estimados con el presupuesto establecido y verificar el consumo de los créditos disponibles.


## RNF-06 – Recuperación

- **Atributo:** Recuperabilidad.
- **Métrica:** Tiempo objetivo de recuperación (RTO) y punto objetivo de recuperación (RPO).
- **Umbral:** RTO menor o igual a 30 minutos y RPO menor o igual a 24 horas.
- **Condición de carga:** Interrupción del servicio o pérdida de datos durante la operación, contando con una copia de seguridad diaria.
- **Verificación:** Simular una interrupción, restaurar el servicio y una copia de seguridad de PostgreSQL, medir el tiempo de recuperación y comprobar la antigüedad de los datos recuperados.

## RNF-07 – Desplegabilidad

- **Atributo:** Desplegabilidad.
- **Métrica:** Tiempo necesario para desplegar el aplicativo.
- **Umbral:** Menor o igual a 10 minutos.
- **Condición de carga:** Instancia EC2 con Docker y Docker Compose instalados, código fuente disponible, conexión a Internet y variables de entorno configuradas.
- **Verificación:** Ejecutar `docker compose up -d --build` y medir el tiempo transcurrido hasta obtener una respuesta HTTP 200 en `/api/health`.

## RNF-08 – Persistencia de datos

- **Atributo:** Persistencia.
- **Métrica:** Porcentaje de registros conservados después de reiniciar los servicios.
- **Umbral:** 100 % de los registros conservados.
- **Condición de carga:** Base de datos con al menos 20 reservas registradas antes de detener y reiniciar los contenedores, sin eliminar el volumen de datos.
- **Verificación:** Consultar los registros antes y después del reinicio mediante PostgreSQL y comprobar que no se hayan perdido datos.

---

## Consideraciones

Los umbrales definidos corresponden a objetivos de calidad del sistema y deberán validarse mediante pruebas.

El despliegue académico utiliza una única instancia EC2, por lo que no garantiza alta disponibilidad ni tolerancia a fallos de infraestructura.

El presupuesto académico corresponde a un escenario de ejecución limitada y no representa el costo de una operación comercial permanente.

La recuperación mediante copias de seguridad requiere implementar y verificar un procedimiento de respaldo y restauración.

El control de concurrencia del aplicativo actual se basa en la disponibilidad de turnos por cancha. La asignación de franjas horarias específicas queda como una mejora futura.
