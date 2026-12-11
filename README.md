# SmartBus

## Miembros del grupo L5-01

1. Espina Apellaniz, David
2. Pérez Gómez, Juan
3. Mukhiddinov, Dilyorbek
4. Oña Conde, Luis

## 1. Introducción al problema

El transporte público en Sevilla, gestionado por TUSSAM, cuenta con una aplicación móvil que usamos a diario, pero que actualmente presenta varios fallos que complican el día a día de los usuarios. Uno de los problemas más comunes y frustrantes es el desajuste en los tiempos de espera; muchas veces la app marca que quedan "3 minutos" para que llegue un autobús que nunca aparece en el tiempo esperado. Además, la aplicación no da ninguna información sobre la ocupación del vehículo. Esto provoca que te quedes esperando en la parada porque la app te indica que el bus está llegando, pero cuando por fin aparece va al 100% de capacidad y no puedes subirte, haciendo que la espera no haya servido de nada. Por otro lado, el método de pago se ha quedado bastante anticuado. En una época en la que casi todo se paga con el móvil mediante NFC (como Apple Pay o Google Pay), el sistema nos sigue obligando a depender exclusivamente de la tarjeta física del bonobús, impidiendo viajar si te la olvidas en casa.

Para solucionar todos estos problemas, en este proyecto proponemos el desarrollo de un nuevo sistema de información llamado "SmartBus". La idea es que esta plataforma integre el aforo en tiempo real de los vehículos junto con la información de la última parada registrada, avisando desde la app si un autobús ya va completo para que la persona pueda buscar una alternativa. También vamos a diseñar el sistema para virtualizar los títulos de transporte actuales, permitiendo a los usuarios vincular su bonobús al móvil para acceder y pagar el viaje directamente acercando el teléfono, igual que hacemos con las tarjetas bancarias.

## 2. Glosario de términos

- Aforo en tiempo real: Número actual de pasajeros a bordo de un autobús en un momento dado.

- Bonobús virtual: Título de transporte digitalizado y almacenado en el teléfono móvil del usuario.

- Método de pago: Puede pagarse con bonobús, efectivo o tarjeta.

- NFC: Tecnología inalámbrica de corto alcance que permite validar el viaje acercando el móvil a la máquina.

- Sistema de Ayuda a la Explotación (SAE): Servidor central que controla por GPS la posición, horarios y rutas de toda la flota de autobuses.

- Tramo: Recorrido entre dos paradas consecutivas de una línea.

- Título de transporte: Soporte físico o digital (billete sencillo, tarjeta mensual, abono) que da derecho a viajar.

- Transbordo: Cambio a otra línea de autobús dentro de un margen de tiempo determinado, aplicando un descuento o coste cero.

- Validación: Acción de registrar el viaje en la máquina al subir, comprobando los permisos y descontando el saldo.

- Validadora: Máquina instalada en el autobús donde el pasajero acerca su tarjeta o móvil para pagar.

- Viaje en curso: Viaje sin fecha y hora de fin.

## 3. Visión general del sistema

### 3.1. Requisitos generales

#### R.G.01. Mejorar la precisión de la información del transporte

Como usuario del transporte público, quiero consultar información precisa y actualizada sobre la ubicación y el tiempo estimado de llegada de los autobuses, para planificar mejor mis desplazamientos.

#### R.G.02. Consultar la ocupación de los autobuses

Como usuario del transporte público, quiero conocer el nivel de ocupación de los autobuses antes de que lleguen a mi parada, para poder elegir la mejor alternativa de transporte.

#### R.G.03. Digitalizar los títulos de transporte

Como usuario del transporte público, quiero utilizar mi bonobús desde el teléfono móvil, para poder pagar y validar mis viajes sin depender exclusivamente de una tarjeta física.

#### R.G.04. Facilitar la gestión del transporte

Como administrador del sistema, quiero disponer de información actualizada sobre la ubicación y la ocupación de los autobuses, para mejorar el seguimiento del servicio y la información proporcionada a los pasajeros.

#### R.G.05. Centralizar la gestión de los diferentes perfiles de usuario

Como administrador del sistema, quiero disponer de un registro centralizado que diferencie entre clientes, conductores y administradores, para poder gestionar los accesos, asignar contratos a los conductores y mantener la seguridad de la plataforma.

#### R.G.06. Administrar el histórico de incidencias y soporte

Como administrador del sistema, quiero recibir y almacenar todas las incidencias reportadas por los conductores y las peticiones de atención al cliente, para poder hacer un seguimiento de su estado hasta su completa resolución.

#### R.G.07. Registrar el historial completo de viajes y transacciones

Como cliente, quiero que el sistema guarde un registro detallado de mis viajes y del método de pago utilizado (bonobús, tarjeta o efectivo), para poder llevar un control personal de mis gastos y mis rutas habituales.

#### R.G.08. Supervisar el estado legal y técnico de la flota

Como administrador del sistema, quiero mantener un inventario actualizado de los autobuses, incluyendo su matrícula, fecha de matriculación y fecha de la próxima ITV, para garantizar que todos los vehículos que operan cumplen con la normativa vigente.

#### R.G.09. Definir y mantener la topología de la red de transporte

Como administrador del sistema, quiero gestionar las líneas de autobuses operativas y el conjunto ordenado de paradas que las componen, para poder estructurar las rutas de la ciudad y permitir que los pasajeros busquen dónde iniciar o finalizar su trayecto.

### 3.2. Usuarios del sistema

- Pasajero: consulta las líneas, las paradas, la ubicación y los tiempos estimados de llegada de los autobuses. También consulta su ocupación, gestiona su bonobús virtual y valida sus viajes mediante NFC.

- Administrador del sistema: gestiona los usuarios (da de alta a los conductores y les asigna contrato), las incidencias notificadas por los conductores y las peticiones de atención al cliente. Además, supervisa el estado del servicio y de la flota (ubicación y ocupación de los autobuses, ITV, líneas, paradas y recaudación) para facilitar su seguimiento y gestión, y configura los parámetros generales del sistema.

- Conductor del bus: lleva el bus y notifica de retrasos o incidencias.

## 4. Catálogo de requisitos

### 4.1. Requisitos funcionales

Todos los requisitos funcionales son consultas que los usuarios pueden realizar sobre el sistema. Las consultas R.F.19 a R.F.28 son consultas complejas: combinan información de varias entidades y requieren agregaciones con agrupación, subconsultas, uniones, comparaciones entre filas de una misma entidad o condiciones de ausencia y de totalidad.

#### R.F.01. Ubicación
- Como usuario quiero consultar la última parada registrada de un autobús, para calcular mejor el tiempo de espera en la parada.

**Pruebas de aceptación**
- Comprobar que, tras registrarse el paso de un autobús por una parada, la consulta devuelve el nombre y el número de orden de esa parada como la última registrada.
- Verificar que, si el autobús todavía no tiene ningún paso registrado, la consulta no devuelve resultados.

#### R.F.02. Capacidad del autobús
- Como usuario quiero consultar cuántos pasajeros lleva un autobús y cuántas plazas libres tiene, para saber si voy a caber.

**Pruebas de aceptación**
- Comprobar que, con capacidad máxima 40 y capacidad restante 18, la consulta devuelve 22 pasajeros a bordo y 18 plazas libres.
- Verificar que la capacidad restante disminuye en 1 cuando un cliente sube al autobús y aumenta en 1 cuando baja..

#### R.F.03. Capacidad máxima
- Como usuario quiero consultar la capacidad máxima de un autobús y si está completo, para no esperar un autobús en el que no podré subir.

**Pruebas de aceptación**
- Comprobar que la consulta devuelve la capacidad máxima registrada en la ficha del autobús.
- Verificar que un autobús con capacidad restante igual a 0 se identifica como completo (RN.02).

#### R.F.04. Registro Autobús
- Como administrador quiero consultar, para un autobús y un día, cuántos pasajeros han subido y cuántos han bajado en cada parada, para auditar su aforo.

**Pruebas de aceptación**

- Comprobar que, si 6 viajes del autobús comienzan en la Parada B y 4 terminan en ella, la consulta devuelve 6 subidas y 4 bajadas para esa parada.
- Verificar que solo se cuentan los viajes del autobús y del día indicados.
  
#### R.F.05. Paradas de cada línea
- Como usuario quiero consultar las paradas de una línea de autobús ordenadas según su número de orden, para saber dónde cogerla.
  
**Pruebas de aceptación**
- Comprobar que, para una línea con las paradas A, B y C, la consulta las devuelve en ese orden.
- Verificar que cada parada se devuelve con su número de orden en la línea, estrictamente creciente (RN.14).
  
#### R.F.06. Paradas
- Como usuario quiero consultar el nombre, la calle y el código de una parada y las líneas que pasan por ella, para saber qué autobuses puedo coger allí.

**Pruebas de aceptación**
- Comprobar que, al consultar una parada, la consulta devuelve todas las líneas que la incluyen.
- Verificar que una parada que no pertenece a ninguna línea devuelve sus datos y ninguna línea.

#### R.F.07. Pagos
- Como administrador quiero consultar los pagos de un periodo, filtrados por método de pago (bonobús, efectivo o tarjeta), con su importe y si son transbordo, para controlar la recaudación.

**Pruebas de aceptación**
- Comprobar que, al filtrar por el método EFECTIVO, solo se devuelven pagos realizados en efectivo.
- Verificar que cada pago se devuelve con la fecha de su viaje, su cantidad y si es transbordo.
  
#### R.F.08. Pagos con bonos
- Como cliente quiero consultar el saldo de mi bonobús, si es ilimitado y si está vinculado a NFC, y los viajes pagados con él, para controlar mi dinero.

**Pruebas de aceptación**
- Comprobar que, tras un viaje de 0,50 € con un saldo inicial de 1,50 €, la consulta muestra un saldo de 1,00 € y ese viaje entre los pagados con el bonobús.
- Verificar que una validación rechazada por saldo insuficiente no aparece entre los viajes, porque no se registra ningún viaje.

#### R.F.09. Trasbordos
- Como cliente quiero consultar los viajes en los que se me ha aplicado transbordo, con la línea de cada viaje, para comprobar mis descuentos.

**Pruebas de aceptación**
- Comprobar que un viaje en la línea 2, realizado 40 minutos después de otro en la línea 1, aparece con importe 0,00 €.
- Verificar que los viajes pagados con tarifa ordinaria (sin transbordo) no aparecen.

#### R.F.10. Tráfico denso o averías
- Como administrador quiero consultar las incidencias no solucionadas de los autobuses de una línea, con su motivo, fecha y hora, estado y conductor, para hacer un seguimiento del servicio.

**Pruebas de aceptación**
- Comprobar que, si un autobús de la línea tiene una incidencia "enviada" y otro una "solucionada", solo se devuelve la primera.
- Verificar que las incidencias se devuelven de la más reciente a la más antigua.

#### R.F.11. Previsión de llegada
- Como usuario quiero consultar cuántas paradas le faltan a un autobús para llegar a la parada que elija, para estimar mi tiempo de espera.

**Pruebas de aceptación**
- Comprobar que, en una línea con las paradas A, B, C y D, un autobús cuya última parada registrada es la B tiene 2 paradas restantes hasta la D.
- Verificar que, si la parada elegida es anterior o igual a la última registrada por el autobús, la consulta no devuelve resultados. El tiempo estimado en minutos se consulta en R.F.19.

#### R.F.12. Saldo e importe máximo recargable
- Como cliente quiero consultar el saldo de mi bonobús y el importe máximo que puedo recargar, para saber cuánto puedo añadir desde la aplicación.

**Pruebas de aceptación**
- Comprobar que, con un saldo de 44 €, la consulta indica un importe máximo recargable de 6 € y que una recarga de 5 € es posible (RN.03, RN.11).
- Verificar que, con un saldo de 48 €, el importe máximo recargable es 2 €, inferior al mínimo de 5 €, por lo que no se permite recargar.

#### R.F.13. Paradas habituales del cliente
- Como cliente quiero consultar las paradas en las que suelo subir o bajar y las líneas que pasan por ellas, para acceder más rápido a ellas.

**Pruebas de aceptación**
- Comprobar que, para un cliente asociado a las paradas A y B, la consulta devuelve esas dos paradas con las líneas que pasan por cada una.
- Verificar que no se devuelven paradas asociadas a otros clientes.

#### R.F.14. Líneas entre dos paradas
- Como usuario quiero consultar las líneas que unen dos paradas, en ese sentido, para elegir una alternativa cuando una línea no está disponible.

**Pruebas de aceptación**
- Comprobar que, para ir de la parada A a la C, se devuelven las líneas en las que A tiene un número de orden menor que C.
- Verificar que no se devuelven las líneas que pasan por C antes que por A.

#### R.F.15. Tiempos entre paradas en una franja horaria
- Como administrador quiero consultar los tiempos que han tardado los autobuses entre dos paradas consecutivas de una línea dentro de una franja horaria, para detectar los tramos con más retraso.

**Pruebas de aceptación**
- Comprobar que, para el tramo A–B y la franja de 8:00 a 9:00, se devuelven todos los pasos registrados en esa franja (por ejemplo, de 4 y 6 minutos).
- Verificar que se excluyen los pasos de otras franjas horarias y los de paradas no consecutivas.

#### R.F.16. Paradas de destino de los viajes en curso
- Como conductor quiero consultar las paradas de destino de los viajes en curso de mi autobús, con el número de pasajeros que bajan en cada una, para no pasarme ninguna.

**Pruebas de aceptación**
- Comprobar que, si dos viajes en curso tienen como parada final la Parada C, la consulta devuelve la Parada C con 2 pasajeros.
- Verificar que no se tienen en cuenta los viajes ya finalizados ni los de otros autobuses.

#### R.F.17. Incidencias notificadas por el conductor
- Como conductor quiero consultar las incidencias que he notificado, con su fecha y hora, motivo y estado, para saber si han sido atendidas.

**Pruebas de aceptación**
- Comprobar que solo se devuelven las incidencias notificadas por el conductor que realiza la consulta.
- Verificar que cada incidencia se devuelve con su estado actual (enviada, en proceso o solucionada).

#### R.F.18. Averías
- Como administrador quiero consultar el historial de incidencias de un autobús, con su conductor y su estado, para gestionar las averías.

**Pruebas de aceptación**
- Comprobar que, para un autobús con dos incidencias, la consulta las devuelve ordenadas por fecha.
- Verificar que no aparecen incidencias de otros autobuses.

#### R.F.19. Llegadas previstas a una parada
- Como usuario quiero consultar, para una parada, los autobuses de las líneas que pasan por ella y que aún no la han alcanzado, con los minutos estimados de llegada, para decidir cuándo salir. El tiempo estimado se calcula sumando el tiempo medio histórico de los tramos que le quedan por recorrer desde su última parada registrada.

**Pruebas de aceptación**
- Comprobar que, en una línea con las paradas A, B, C y D, un autobús cuya última parada es la B y un tiempo medio histórico de 3 minutos por tramo, la Parada D muestra 6 minutos de espera.
- Verificar que se excluyen los autobuses cuya última parada es igual o posterior a la consultada y los que están completos (RN.02).

#### R.F.20. Autobuses con ocupación alta
- Como administrador quiero consultar, por línea, los autobuses cuya ocupación supera el 80 %, con su porcentaje, su nivel (alta o completo) y su última parada registrada, para valorar refuerzos del servicio.

**Pruebas de aceptación**
- Comprobar que un autobús de 40 plazas con capacidad restante 4 aparece (90 %, alta) y que uno con capacidad restante 18 no aparece (55 %).
- Verificar que un autobús con capacidad restante 0 aparece con el nivel "completo" y en primer lugar.

#### R.F.21. Tiempo medio histórico por tramo
- Como administrador quiero consultar el tiempo medio que tardan los autobuses entre cada par de paradas consecutivas de una línea, por día de la semana y franja horaria, para calcular previsiones realistas.

**Pruebas de aceptación**
- Comprobar que dos pasos por el tramo A–B un lunes entre las 8:00 y las 9:00, de 4 y 6 minutos, dan un tiempo medio de 5 minutos para ese día y franja.
- Verificar que los pasos de otros días de la semana no se mezclan y que solo se consideran paradas consecutivas.

#### R.F.22. Revisión de transbordos
- Como administrador quiero consultar los pares de viajes pagados con un mismo bonobús, en líneas distintas y con menos de 60 minutos de diferencia, indicando si el pago del segundo viaje está marcado como transbordo, para detectar descuentos mal aplicados.


**Pruebas de aceptación**
- Comprobar que un viaje en la línea 1 a las 10:00 y otro en la línea 2 a las 10:40 aparecen como par con transbordo aplicado (importe 0,00 €), y que otro par a las 10:00 y 10:30 con el pago no marcado como trasbordo aparece como transbordo no aplicado (RN.06, RN.07, RN.10).
- Verificar que no aparecen los pares de viajes en la misma línea ni los separados por 60 minutos o más.

#### R.F.23. Recaudación por línea y método de pago
- Como administrador quiero consultar, en un periodo, el número de viajes y el importe recaudado por línea y método de pago, para analizar la recaudación.

**Pruebas de aceptación**
- Comprobar que 10 pagos de 0,50 € en efectivo en una línea dan 10 viajes y 5,00 € para el método EFECTIVO.
- Verificar que 4 pagos con bonobús, uno de ellos transbordo de 0,00 €, dan 4 viajes y 1,50 € para el método BONOBUS.

#### R.F.24. Flota con ITV próxima e incidencias abiertas
- Como administrador quiero consultar los autobuses con la ITV vencida o que vence en los próximos 30 días, con su línea y el número de incidencias sin resolver, para garantizar que cumplen la normativa.

**Pruebas de aceptación**
- Comprobar que un autobús con la ITV vencida hace 5 días aparece como "vencida" y otro que vence en 20 días aparece como "próxima".
- Verificar que un autobús cuya ITV vence en 90 días no aparece y que las incidencias en estado "solucionada" no se cuentan.

#### R.F.25. Carga de trabajo de los administradores
- Como administrador quiero consultar, por cada administrador, el número de peticiones de atención al cliente en espera o procesando y de incidencias enviadas o en proceso que gestiona, con el total, para repartir el trabajo.

**Pruebas de aceptación**
- Comprobar que un administrador con 2 peticiones de atención en espera y 1 incidencia en proceso aparece con un total de 3.
- Verificar que las peticiones finalizadas y las incidencias solucionadas no se cuentan.

#### R.F.26. Clientes con saldo insuficiente para su uso habitual
- Como administrador quiero consultar los bonobuses no ilimitados cuyo saldo es inferior al gasto semanal medio de los viajes pagados con ellos en las últimas 4 semanas, para sugerir una recarga a sus clientes.

**Pruebas de aceptación**
- Comprobar que un bonobús con 8 viajes de 0,50 € en las últimas 4 semanas (1,00 € por semana) y saldo de 0,80 € aparece, y que con un saldo de 1,50 € no aparece.
- Verificar que no aparecen los bonobuses ilimitados ni los que no tienen viajes en ese periodo.

#### R.F.27. Clientes que han usado todas las líneas
- Como administrador quiero consultar los clientes con al menos un viaje pagado con bonobús en cada línea que tiene autobuses asignados, para identificar a los usuarios más activos de la red.

**Pruebas de aceptación**
- Comprobar que, con 3 líneas con autobuses asignados, un cliente con viajes con bonobús en las 3 aparece.
- Verificar que un cliente con viajes solo en 2 de las 3 líneas no aparece.

#### R.F.28. Paradas sin servicio reciente
- Como administrador quiero consultar las paradas por las que no ha pasado ningún autobús en las últimas 2 horas, para detectar cortes o zonas sin cobertura.

**Pruebas de aceptación**
- Comprobar que una parada cuyo último paso fue hace 2 días aparece y que una con un paso hace 1 hora no aparece.
- Verificar que una parada que no pertenece a ninguna línea también aparece.

#### 4.1.1. Requisitos de información

##### R.I.01. Usuario
Como usuario quiero poder registrarme en la base de datos, quiero registrar mi nombre, apellidos, email (único), contraseña y la fecha de registro.
##### R.I.02. Administrador
Como administrador quiero registrarme en la base de datos para contratar usuarios y gestionar incidencias.
##### R.I.03. Conductor
Como conductor quiero registrarme en la base de datos a la vez que mi contrato para asignarme autobuses y para notificar incidencias.
##### R.I.04. Cliente
Como cliente quiero registrarme en la base de datos, que se me asigne un bonobus para realizar viajes en los autobuses.
##### R.I.05. Incidencia
Como conductor quiero registrar notificar incidencias con su fecha y hora, su motivo y su estado, que puede ser enviada, en proceso, solucionada. Además, como administrador quiero poder gestionar estas incidencias.
##### R.I.06. Bus
Como administrador quiero registrar los autobuses en la base de datos con su matrícula, su fecha de matriculación, la fecha de la próxima itv, y la capacidad restante, que se inicializará con la capacidad total del autobús, restará en 1 cada vez que un cliente suba en él y subirá en 1 cada vez que un cliente baje de él; para asignarle conductores, lineas de buses y paradas en estas líneas. 
##### R.I.07. Linea Bus
Como usuario quiero poder tener las líneas de los autobuses con su número, un booleano para saber si es de idayvuelta o es circular, la parada de inicio y la parada de fin, para asignarle las paradas y los autobuses que la recorran.
##### R.I.08. Paradas
Como usuario quiero poder ver las paradas disponibles con su nombre, su calle y su código para que los buses puedan ir a ellas.
##### R.I.09. Parada Línea
Como usuario quiero poder ver las paradas pertenecientes a la línea con su número de parada, para saber las paradas pertenecientes a cada línea de bus.
##### R.I.10. Parada Bus
Como usuario quiero poder saber la parada por la que pasa un bus, la hora de llegada y la hora de salida (ambas fecha y hora) para poder ver donde se encuentra el autobús.
##### R.I.11. Atención al cliente
Como cliente quiero poder acceder a la atención al cliente, indicando la fechayhora, el estado que puede ser en espera, procesando o finalizada y el motivo para que el administrador la gestione y la solucione cuanto antes.
##### R.I.12. Viaje
Como cliente quiero poder registrar mis viajes, con la fecha y hora de inicio, la fecha y hora de fin, la parada inicio y la parada fin, para poder realizar los pagos correspondientes, y para poder actualizar la capacidad del bus; el cliente se identifica a través del bonobús, los viajes en efectivo o con tarjeta no tienen cliente asociado.
##### R.I.13. Pago
Como cliente quiero poder registrar mis pagos, con la cantidad correspondiente (por defecto 0,50 €), si es o no transbordo y su método de pago, para poder gestionarlos.
##### R.I.14. Bonobus
Como cliente quiero saber si mi pago se ha realizado con bonobus, así como el saldo restante, si es o no ilimitado y si está vinculado a NFC, para poder gestionar mi dinero.
##### R.I.15. Método de pago
Como cliente quiero saber con qué método se ha realizado cada pago, que puede ser bonobús, efectivo o tarjeta bancaria, para poder organizar mi dinero.

#### 4.1.2. Reglas de negocio

#### RN.01. Saldo suficiente
Para que una validación NFC sea exitosa, el saldo del bonobús virtual debe ser igual o superior al coste de la tarifa vigente.

**Pruebas de aceptación**
- Comprobar que, con un saldo de 0,50 € y una tarifa de 0,50 €, la validación NFC se acepta y el saldo queda en 0,00 €.
- Verificar que, con un saldo de 0,30 €, la validación se rechaza, el saldo no cambia y no se registra ningún viaje.

#### RN.02. Autobús completo
Si la capacidad restante de un autobús llega a 0, el autobús se considera completo y se ocultará el tiempo de llegada para los usuarios de la siguiente parada.

**Pruebas de aceptación**
- Comprobar que un autobús con capacidad máxima 40 y capacidad restante 1 queda con capacidad restante 0 cuando sube un cliente, se identifica como completo y deja de mostrarse su tiempo de llegada.
- Verificar que un autobús con capacidad restante 5 no se considera completo y su tiempo de llegada se sigue mostrando.

#### RN.03. Límite de saldo
El saldo máximo acumulable en un bonobús virtual recargable no podrá superar los 50 €.

**Pruebas de aceptación**
- Comprobar que, con un saldo de 45 €, una recarga de 5 € se acepta y el saldo queda en 50 €.
- Verificar que, con un saldo de 46 €, una recarga de 5 € se rechaza y el saldo sigue en 46 €.

#### RN.04. Aforo lógico
El número actual de pasajeros a bordo de un autobús nunca puede ser un valor negativo y la capacidad restante no puede ser mayor que la capacidad máxima.

**Pruebas de aceptación**
- Comprobar que, con capacidad restante 40 y capacidad máxima 40 (autobús vacío), no se admite una bajada: la capacidad restante sigue en 40.
- Verificar que, con capacidad restante 0, no se admite una subida: la capacidad restante nunca queda en negativo.

#### RN.05. Bloqueo antifraude
Si el sistema registra más de cinco validaciones consecutivas del mismo título de transporte en la misma máquina en menos de 2 minutos, el bonobús virtual se bloqueará temporalmente.

**Pruebas de aceptación**
- Comprobar que seis validaciones consecutivas del mismo bonobús en la misma máquina en 90 segundos bloquean temporalmente el bonobús.
- Verificar que cinco validaciones en 90 segundos, o seis validaciones repartidas en más de 2 minutos, no bloquean el bonobús.

#### RN.06. Descuento en el trasbordo
Al pagar varios billetes con el mismo bonobús, el sistema solo aplicará el descuento de trasbordo a un número de validaciones igual al de viajes abonados en el autobús de origen. El viaje en trasbordo cuesta 0,00 €.

**Pruebas de aceptación**
- Comprobar que, tras un viaje pagado en la línea 1, un segundo viaje con el mismo bonobús en la línea 2 a los 40 minutos se registra como trasbordo con importe 0,00 €.
- Verificar que, con un único viaje pagado en la línea 1 y dos validaciones posteriores en la línea 2 dentro de la hora, solo una se registra como trasbordo y la otra paga 0,50 €.

#### RN.07. Hora de descuento de trasbordo
Para que se efectúe el descuento del trasbordo tiene que pasar menos de 1 hora entre los inicios de ambos viajes.

**Pruebas de aceptación**
- Comprobar que dos viajes en líneas distintas que empiezan a las 10:00 y a las 10:59 aplican trasbordo en el segundo.
- Verificar que dos viajes en líneas distintas que empiezan a las 10:00 y a las 11:00 no aplican trasbordo, porque 60 minutos no es menos de 1 hora.

#### RN.08. Tarifa base por viaje
La tarifa base es 0,50 € para todo viaje que no sea trasbordo.

**Pruebas de aceptación**
- Comprobar que el pago de un viaje que no es trasbordo tiene cantidad 0,50 €.
- Verificar que el pago de un viaje con trasbordo no cobra la tarifa base y tiene cantidad 0,00 €.

#### RN.09. Validación para solicitar parada de bajada
Un pasajero solo podrá solicitar una parada de bajada desde la app si cuenta con una validación activa en ese mismo autobús y la parada seleccionada es posterior a la última parada superada por el vehículo.

**Pruebas de aceptación**
- Comprobar que un cliente con un viaje en curso en un autobús cuya última parada superada es la B puede solicitar la parada C, y la solicitud se acepta.
- Verificar que se rechaza la solicitud de la parada A (anterior a la B), y también la de un cliente sin viaje en curso en ese autobús.

#### RN.10. Cambio de línea en el trasbordo
El descuento por trasbordo solo se aplicará si la segunda validación se realiza en una línea de autobús distinta a la del primer viaje.

**Pruebas de aceptación**
- Comprobar que un viaje en la línea 1 y otro en la línea 2 a los 30 minutos aplican trasbordo en el segundo.
- Verificar que un viaje en la línea 1 y otro en la misma línea 1 a los 30 minutos no aplican trasbordo y el segundo paga 0,50 €.

#### RN.11. Importe mínimo de recarga
Las recargas de saldo del bonobús virtual desde la aplicación deberán ser de un importe mínimo de 5,00 €.

**Pruebas de aceptación**
- Comprobar que una recarga de 5,00 € sobre un saldo de 10 € se acepta y el saldo queda en 15 €.
- Verificar que una recarga de 4,99 € se rechaza y el saldo no cambia.

#### RN.12. Saldo no negativo
El saldo no puede ser menor que 0.

**Pruebas de aceptación**
- Comprobar que un bonobús con saldo 0,50 € puede pagar un viaje de 0,50 € y queda con saldo 0,00 €.
- Verificar que un pago de 0,50 € con un saldo de 0,30 € se rechaza y el saldo sigue en 0,30 €.

#### RN.13. Coherencia del método de pago
El método de pago de un viaje es BONOBUS si y solo si el viaje está asociado a un bonobús. Únicamente en ese caso se descuenta el importe del saldo del bonobús.

**Pruebas de aceptación**
- Comprobar que un viaje asociado a un bonobús tiene método BONOBUS y se descuenta su importe del saldo.
- Verificar que un viaje en efectivo o con tarjeta no tiene bonobús y no modifica el saldo de ningún bonobús, y que se rechaza un pago con método BONOBUS sin bonobús asociado.

#### RN.14. Identificadores únicos
No puede haber dos usuarios con el mismo email, dos autobuses con la misma matrícula, dos paradas con el mismo código ni dos líneas con el mismo número. Dentro de una misma línea, tampoco puede haber dos paradas con el mismo número de orden.

**Pruebas de aceptación**
- Comprobar que se rechaza registrar un segundo usuario con un email ya existente, y lo mismo con una matrícula, un código de parada o un número de línea repetidos.
- Verificar que dos paradas de la misma línea no pueden tener el mismo número de orden, pero sí pueden tenerlo dos paradas de líneas distintas.

#### RN.15. Estados de incidencia
El estado de una incidencia solo puede ser "enviada", "en proceso" o "solucionada". Toda incidencia se registra inicialmente con estado "enviada".

**Pruebas de aceptación**
- Comprobar que una incidencia nueva se registra con estado "enviada" y puede pasar a "en proceso" y a "solucionada".
- Verificar que se rechaza un estado que no sea "enviada", "en proceso" o "solucionada", como "pendiente".

#### RN.16. Estados de atención al cliente
El estado de una petición de atención al cliente solo puede ser "en espera", "procesando" o "finalizada".

**Pruebas de aceptación**
- Comprobar que una petición de atención al cliente puede tener los estados "en espera", "procesando" y "finalizada".
- Verificar que se rechaza un estado distinto de esos tres, como "cancelada".

#### RN.17. Coherencia temporal
La fecha y hora de fin de un viaje no puede ser anterior a la de su inicio. La hora de salida de una parada no puede ser anterior a la hora de llegada. La fecha de la próxima ITV de un autobús es posterior a su fecha de matriculación.

**Pruebas de aceptación**
- Comprobar que un viaje que empieza a las 10:00 y termina a las 10:25 se acepta.
- Verificar que se rechaza un viaje con inicio a las 10:00 y fin a las 09:55, y un paso por parada con hora de salida anterior a la de llegada.
- Verificar que se rechaza un autobús matriculado el 01/03/2020 con la fecha de próxima ITV anterior a esa fecha.



### 4.3. Requisitos no funcionales

#### R.N.F.01. Rendimiento de la aplicación

Como usuario del transporte público, quiero que la aplicación responda rápidamente a mis consultas, para consultar la información de los autobuses sin esperas innecesarias.

**Criterio de aceptación**

- Las consultas de ubicación, paradas y ocupación deben responder en menos de 1 segundos en condiciones normales de funcionamiento.
- Las consultas principales deben responder en menos de 2 segundos con hasta 1.000 usuarios concurrentes.

#### R.N.F.02. Actualización de la información

Como usuario del transporte público, quiero que la información sobre la ubicación y la ocupación de los autobuses se actualice periódicamente, para tomar decisiones basadas en datos recientes.

**Criterio de aceptación**

- La aplicación debe mostrar cuándo se actualizaron por última vez los datos de ubicación y ocupación.
- La aplicación debe indicar cuando la información disponible está desactualizada o no se puede obtener.

#### R.N.F.03. Seguridad y privacidad

Como usuario del transporte público, quiero que mis datos personales y la información de mi bonobús estén protegidos, para evitar accesos y operaciones no autorizados.

**Criterio de aceptación**

- Solo los usuarios autorizados pueden acceder a la información privada de su cuenta.
- Las operaciones de consulta y modificación del bonobús deben verificar los permisos correspondientes.

#### R.N.F.04. Disponibilidad del sistema

Como usuario del transporte público, quiero que SmartBus esté disponible cuando necesite consultar información o utilizar mi bonobús virtual, para poder planificar y realizar mis viajes.

**Criterio de aceptación**

- Si el servicio no está disponible, la aplicación debe informar al usuario y no mostrar datos antiguos como si fueran actuales.

#### R.N.F.05. Usabilidad y accesibilidad

Como usuario del transporte público, quiero que la aplicación tenga una interfaz clara y fácil de utilizar, para consultar información y realizar operaciones sin dificultad.

**Criterio de aceptación**

- Los mensajes de error deben explicar el problema y, cuando sea posible, indicar cómo continuar.
- Las funciones principales, como consultar una parada, comprobar la ocupación y acceder al bonobús virtual, deben estar identificadas claramente.

#### R.N.F.06. Precisión de la ubicación

La información GPS debe permitir conocer la posición del autobús con suficiente precisión.

**Criterio de aceptación**

- En condiciones normales, el error de ubicación no debe superar los 20 metros

#### R.N.F.07. Tiempo de validación NFC

La validación del bonobús virtual debe realizarse rápidamente para evitar colas al subir al autobús.

**Criterio de aceptación**

- El resultado de la validación debe mostrarse en menos de 2 segundos en condiciones normales.

#### R.N.F.08. Gestión de la pérdida de conexión

La aplicación debe informar de los problemas de conectividad sin presentar información desactualizada como si fuera actual.

**Criterio de aceptación**

- Si se pierde la conexión, debe mostrarse un aviso y la hora de la última actualización disponible.

#### R.N.F.09. Compatibilidad

La aplicación debe funcionar correctamente en los dispositivos móviles y relojes intelegentes compatibles con el proyecto.

**Criterio de aceptación**

- Mantener las funciones principales en las versiones de Android e iOS que se definan como compatibles.

#### R.N.F.10. Protección de las operaciones de pago

El sistema debe garantizar que las operaciones de validación y descuento de saldo se procesen de forma consistente.

**Criterio de aceptación**

- Una misma operación identificada no debe descontar el saldo más de una vez, aunque se reintente por un fallo de conexión.



## 6. Escenarios de prueba

Cada escenario describe una situación concreta, con datos de ejemplo, que debe poder representarse con el modelo conceptual (apartado 7.1) y cumplir los requisitos y reglas de negocio indicados. Los diagramas de objetos de cada escenario se encuentran en el apartado 7.2.

### EP-01. Registro de un cliente y asignación de bonobús

**Requisitos relacionados:** R.I.01, R.I.04, R.I.14, RN.14.

**Descripción textual:**

Un nuevo usuario, Lucía Ramos Díaz, accede a SmartBus y se registra introduciendo su nombre, apellidos, correo electrónico y contraseña. El sistema crea un objeto de tipo Cliente, almacena sus datos personales y registra su fecha de registro. A continuación, se le asigna un bonobús virtual, con saldo 0,00 €, no ilimitado y vinculado a NFC, que queda asociado a su cuenta.

Se comprueba también que, si otra persona intenta registrarse con el mismo correo electrónico, el sistema rechaza el registro (RN.14).

**Resultado esperado:**

El cliente queda registrado correctamente y existe una asociación entre el objeto Cliente y su objeto Bonobus, de modo que el sistema puede identificar qué bonobús pertenece al cliente. El segundo registro con el mismo correo no crea ningún usuario.

**Objetos implicados:** Cliente (subclase de Usuario), Bonobus.

### EP-02. Consulta de las paradas de una línea

**Requisitos relacionados:** R.F.05, R.I.07, R.I.08, R.I.09, RN.14.

**Descripción textual:**

Un pasajero accede a la aplicación y selecciona la línea 1, que tiene tres paradas registradas: Parada A, Parada B y Parada C. Cada parada está asociada a la línea mediante un objeto Paradalinea que indica el número de orden que ocupa en el recorrido: 1, 2 y 3 respectivamente.

Cuando el pasajero consulta la línea, el sistema recupera las paradas y las muestra ordenadas por su número de orden. Se comprueba también que no puede haber dos paradas con el mismo número de orden en la misma línea (RN.14).

**Resultado esperado:**

La aplicación muestra las paradas en el orden A (1), B (2) y C (3), permitiendo identificar el recorrido completo de la línea.

**Objetos implicados:** Linea bus, Parada, Paradalinea.

### EP-03. Consulta de la ubicación y del tiempo estimado de llegada

**Requisitos relacionados:** R.F.01, R.F.11, R.F.19, R.F.21, R.I.10, RN.02.

**Descripción textual:**

Un pasajero espera en la Parada D de la línea 1, cuyo recorrido está formado por las paradas A, B, C y D (con números de orden 1, 2, 3 y 4).

Un autobús de esa línea ha completado su paso por la Parada B, por lo que el sistema tiene registrado un objeto ParadaBus que enlaza al autobús con la Parada B como su última parada registrada. Al pasajero le quedan por esperar los tramos B–C y C–D, es decir, 4 − 2 = 2 paradas. El tiempo medio histórico de cada tramo es de 3 minutos.

**Resultado esperado:**

La aplicación muestra la Parada B como última parada registrada del autobús, indica que le faltan 2 paradas para llegar a la Parada D y presenta una estimación de llegada de 2 × 3 = 6 minutos. El autobús no está completo (capacidad restante distinta de 0), por lo que su tiempo de llegada se muestra (RN.02).

**Objetos implicados:** Bus, Linea bus, Parada, Paradalinea, ParadaBus.

### EP-04. Actualización de la ocupación del autobús

**Requisitos relacionados:** R.F.02, R.F.04, R.I.06, R.I.10, R.I.12, RN.04.

**Descripción textual:**

Un autobús tiene una capacidad máxima de 40 pasajeros y lleva 20 personas a bordo (capacidad restante 20).

Al llegar a la Parada B, el sistema registra su paso (ParadaBus). En esa parada comienzan 6 viajes (seis pasajeros suben) y terminan 4 viajes (cuatro pasajeros bajan). Cada viaje que comienza resta 1 a la capacidad restante del autobús y cada viaje que termina suma 1.

**Resultado esperado:**

La capacidad restante del autobús pasa a ser 20 − 6 + 4 = 18, es decir, hay 22 pasajeros a bordo y 18 plazas libres (R.F.02). La consulta de registro del autobús para ese día devuelve 6 subidas y 4 bajadas en la Parada B (R.F.04). En ningún momento la capacidad restante es negativa ni mayor que la capacidad máxima (RN.04).

**Objetos implicados:** Bus, Viaje, ParadaBus, Paradalinea, Parada, Linea bus.

### EP-05. Autobús que alcanza su capacidad máxima

**Requisitos relacionados:** R.F.03, R.F.19, R.I.06, RN.02, RN.04.

**Descripción textual:**

Un autobús con capacidad máxima de 40 pasajeros lleva 39 personas a bordo (capacidad restante 1).

En la siguiente parada, una cliente valida correctamente su viaje con el bonobús virtual y sube al autobús. Se registra el viaje, el pago de 0,50 € y se descuenta del saldo del bonobús. La capacidad restante del autobús baja de 1 a 0.

**Resultado esperado:**

El autobús queda con capacidad restante 0 y se identifica como completo (RN.02), por lo que su tiempo de llegada deja de mostrarse a los usuarios de las siguientes paradas y no aparece en las llegadas previstas (R.F.19). Con capacidad restante 0 el sistema no admite una nueva subida (RN.04).

**Objetos implicados:** Bus, Cliente, Bonobus, Viaje, Pago.

### EP-06. Validación de un viaje con bonobús virtual

**Requisitos relacionados:** R.F.08, R.I.12, R.I.13, R.I.14, RN.01, RN.08, RN.12, RN.13.

**Descripción textual:**

Una cliente tiene un bonobús virtual con un saldo de 1,50 € y quiere subir a un autobús. Al acercar su teléfono al lector NFC, el sistema comprueba que el saldo es suficiente para pagar la tarifa base de 0,50 € (RN.01, RN.08). La validación se acepta, se registra el viaje asociado al bonobús, se genera un pago con método BONOBUS (RN.13) y se descuenta el importe, dejando un saldo de 1,00 €.

Se comprueba también el caso de otro cliente cuyo bonobús tiene solo 0,30 €. Como el saldo es inferior a la tarifa, la validación se rechaza (RN.01, RN.12).

**Resultado esperado:**

Con saldo suficiente, se registra el viaje, se genera el pago de 0,50 € con método BONOBUS y el saldo del bonobús queda en 1,00 €. Con saldo insuficiente, se rechaza la operación: el saldo sigue en 0,30 € y no se registra ningún viaje ni pago.

**Objetos implicados:** Cliente, Bonobus, Viaje, Pago, Bus.

### EP-07. Recarga del saldo del bonobús virtual

**Requisitos relacionados:** R.F.12, R.I.14, RN.03, RN.11, RN.12.

**Descripción textual:**

Se prueban tres recargas desde la aplicación:

- Una cliente con un bonobús virtual de 44 € solicita una recarga de 5 €. El importe alcanza el mínimo de 5 € (RN.11) y el saldo resultante, 49 €, no supera el máximo de 50 € (RN.03).
- Un cliente con un bonobús de 48 € solicita una recarga de 5 €. El saldo resultante sería 53 €, que supera el máximo permitido (RN.03).
- Una cliente con un bonobús de 10 € solicita una recarga de 4,99 €, inferior al mínimo de 5 € (RN.11).

**Resultado esperado:**

La primera recarga se acepta y el saldo pasa a 49 €. Las otras dos se rechazan y los saldos se mantienen en 48 € y 10 € respectivamente. En ningún caso el saldo queda por debajo de 0 € ni por encima de 50 € (RN.12, RN.03).

**Objetos implicados:** Cliente, Bonobus.

### EP-08. Aplicación del descuento por trasbordo

**Requisitos relacionados:** R.F.09, R.F.22, R.I.12, R.I.13, RN.06, RN.07, RN.08, RN.10.

**Descripción textual:**

Una cliente con un bonobús virtual de 1,50 € sube a las 10:00 a un autobús de la línea 1. El sistema registra el viaje y un pago de 0,50 € que no es trasbordo (RN.08).

A las 10:40 la misma cliente sube a un autobús de la línea 2 y vuelve a usar su bonobús. Como la línea es distinta (RN.10) y han pasado menos de 60 minutos entre los inicios de ambos viajes (RN.07), el sistema registra el segundo viaje como trasbordo y su pago es de 0,00 € (RN.06).

Se comprueba también que no se aplica el descuento cuando el segundo viaje es en la misma línea, cuando empieza 60 minutos o más después del primero, o cuando ya se ha concedido un trasbordo por cada viaje pagado (RN.06).

**Resultado esperado:**

El segundo pago queda marcado como trasbordo con cantidad 0,00 € y el saldo del bonobús queda en 1,00 €. En los demás casos se aplica la tarifa base de 0,50 €.

**Objetos implicados:** Cliente, Bonobus, Viaje, Pago, Bus, Linea bus.

### EP-09. Solicitud de parada de bajada

**Requisitos relacionados:** R.F.16, R.I.12, RN.09.

**Descripción textual:**

Una cliente viaja en un autobús de la línea 5 con un viaje en curso (sin fecha y hora de fin) asociado a ese autobús. El autobús acaba de superar la Parada B (número de orden 2) y la siguiente de su recorrido es la Parada C (número de orden 3).

La cliente solicita bajarse en la Parada C desde la aplicación. El sistema comprueba que tiene un viaje en curso en ese autobús y que la parada solicitada es posterior a la última parada superada por el vehículo (RN.09). La solicitud se acepta y se comunica al conductor, que la ve entre las paradas de destino de los viajes en curso de su autobús (R.F.16).

**Resultado esperado:**

El sistema acepta la solicitud y la Parada C figura como destino del viaje en curso, con 1 pasajero que baja en ella. Se rechaza la solicitud de una parada anterior a la última superada (por ejemplo, la Parada A) y la de un cliente sin viaje en curso en ese autobús.

**Objetos implicados:** Cliente, Bonobus, Viaje, Bus, Conductor, Linea bus, ParadaBus, Paradalinea, Parada.

### EP-10. Notificación de avería de un autobús

**Requisitos relacionados:** R.F.10, R.F.17, R.F.18, R.I.05, RN.15.

**Descripción textual:**

Un conductor está realizando un servicio con un autobús de la línea 1 y acaba de pasar por la Parada C. Durante el recorrido el vehículo sufre una avería. El conductor accede al sistema y notifica la incidencia indicando el motivo, y el sistema registra su fecha y hora.

La incidencia queda asociada al conductor que la notifica, al autobús afectado y a un administrador que la gestiona. Su estado inicial es "enviada" (RN.15). Posteriormente, el administrador consulta las incidencias no solucionadas de la línea (R.F.10) y actualiza el estado de la incidencia a "en proceso" y después a "solucionada".

**Resultado esperado:**

La incidencia queda registrada con estado "enviada" y asociada al conductor y al autobús. El conductor la ve entre las incidencias que ha notificado (R.F.17) y aparece en el historial de incidencias del autobús (R.F.18). El administrador puede cambiar su estado únicamente entre "enviada", "en proceso" y "solucionada" (RN.15).

**Objetos implicados:** Conductor, Admin, Bus, Incidencia, Linea bus, ParadaBus.
## 7. Modelo conceptual

### 7.1. Diagramas de clases UML

<img width="1946" height="1195" alt="iissi1diagrama-v2" src="https://github.com/user-attachments/assets/0f68855d-4cf7-4286-a593-1a42f4e56273" />



### 7.2. Escenarios de prueba

En este apartado se representan los escenarios de prueba del sistema SmartBus mediante diagramas de objetos UML.

Cada escenario incluye una descripción textual de la situación planteada, el resultado esperado y un diagrama de objetos que representa las instancias de las clases implicadas y sus relaciones.

#### EP-01. Registro de un cliente y asignación de bonobús

**Historia relacionada:** HU-01.

**Descripción textual:**

Un nuevo usuario accede a SmartBus y realiza su registro introduciendo su nombre, apellidos, correo electrónico y contraseña. El sistema crea un objeto de tipo Cliente, almacena sus datos personales y registra su fecha de alta. A continuación, se le asigna un bonobús virtual que queda asociado a su cuenta.

**Resultado esperado:**

El cliente queda registrado correctamente y existe una asociación entre el objeto Cliente y su correspondiente Bonobús. El sistema permite identificar qué bonobús pertenece al usuario.

![title EP-01](/img/titleEP-01.png)

#### EP-02. Consulta de las paradas de una línea

**Historia relacionada:** HU-02.

**Descripción textual:**

Un pasajero accede a la aplicación y selecciona una línea de autobús que tiene tres paradas registradas: Parada A, Parada B y Parada C. Estas paradas están asociadas a la línea mediante sus correspondientes registros de ParadaLinea, indicando el orden que ocupan dentro del recorrido.

Cuando el pasajero consulta la línea, el sistema recupera las paradas y las muestra siguiendo el orden establecido.

**Resultado esperado:**

La aplicación muestra las tres paradas correctamente ordenadas, permitiendo identificar el recorrido completo de la línea.

![title EP-02](/img/titleEP-02.png)

#### EP-03. Consulta de la ubicación y tiempo estimado de llegada

**Historia relacionada:** HU-03.

**Descripción textual:**

Un pasajero se encuentra esperando en la Parada D de una línea cuyo recorrido está formado por las paradas A, B, C y D.

Un autobús ha completado su paso por la Parada B, por lo que el sistema registra esta última parada como su ubicación conocida.

Si el tiempo estimado para recorrer cada tramo pendiente es de tres minutos, el sistema calcula que el autobús tardará aproximadamente seis minutos en llegar a la Parada D.

**Resultado esperado:**

La aplicación muestra la Parada B como última parada registrada del autobús y presenta una estimación de llegada de seis minutos a la Parada D.

![title EP-03](/img/titleEP-03.png)

#### EP-04. Actualización de la ocupación del autobús

**Historia relacionada:** HU-04.

**Descripción textual:**

Un autobús tiene una capacidad máxima de 40 pasajeros y actualmente transporta a 20 personas.

Al llegar a una parada, seis pasajeros suben al vehículo y cuatro se bajan. Tras el cierre de puertas, el sistema registra las nuevas entradas y salidas y actualiza el número de viajeros a bordo.

La ocupación resultante es de 22 pasajeros, por lo que quedan 18 plazas disponibles.

**Resultado esperado:**

El sistema actualiza la ocupación del autobús a 22 pasajeros y su capacidad restante a 18 plazas. Esta información queda disponible para los usuarios de las siguientes paradas.

![title EP-04](/img/titleEP-04.png)

#### EP-05. Autobús que alcanza su capacidad máxima

**Historia relacionada:** HU-05.

**Descripción textual:**

Un autobús con capacidad máxima para 40 pasajeros transporta actualmente a 39 personas.

En la siguiente parada, un nuevo pasajero valida correctamente su viaje y accede al vehículo. El sistema incrementa el número de pasajeros a 40, alcanzando así su capacidad máxima.

Como consecuencia, el autobús pasa al estado "Completo", impidiendo que se emitan nuevos billetes virtuales para ese vehículo mientras permanezca lleno.

**Resultado esperado:**

El autobús aparece identificado como completo y su capacidad restante es de cero plazas. La aplicación oculta el tiempo de llegada de ese vehículo para los usuarios de las siguientes paradas, según la regla de negocio definida.

![title EP-05](/img/titleEP-05.png)

#### EP-06. Validación de un viaje con bonobús virtual

**Historia relacionada:** HU-06.

**Descripción textual:**

Un cliente tiene un bonobús virtual con un saldo disponible de 1,50 € y desea subir a un autobús.

Al acercar su teléfono móvil al lector NFC, el sistema comprueba que el bonobús dispone de saldo suficiente para pagar la tarifa ordinaria de 0,50 €.

La validación se autoriza, se registra el viaje y se descuenta el importe correspondiente, dejando un saldo de 1,00 €.

También se comprueba el caso de un cliente cuyo bonobús dispone únicamente de 0,30 €. En esta situación, el sistema debe rechazar la validación porque el saldo es insuficiente.

**Resultado esperado:**

Cuando existe saldo suficiente, se registra el viaje, se genera el pago correspondiente y se actualiza el saldo del bonobús. Cuando el saldo es insuficiente, se rechaza la operación sin descontar dinero ni registrar un viaje válido.

![title EP-06](/img/titleEP-06.png)

#### EP-07. Recarga del saldo del bonobús virtual

**Historia relacionada:** HU-07.

**Descripción textual:**

Un cliente dispone de un bonobús virtual con un saldo de 44 € y solicita una recarga de 5 € desde la aplicación.

El sistema comprueba que el importe cumple el mínimo de recarga establecido y que el saldo resultante no supera el máximo permitido de 50 €.

La operación se autoriza y el saldo del bonobús pasa a ser de 49 €.

Posteriormente, se prueba una recarga de 5 € sobre un bonobús que ya dispone de 48 €. En este caso, la operación debe rechazarse porque el saldo resultante superaría el máximo permitido.

También se comprueba que una recarga inferior a 5 € sea rechazada.

**Resultado esperado:**

El sistema permite las recargas que cumplen las restricciones y rechaza aquellas que no respetan el importe mínimo o el saldo máximo establecido.

![title EP-07](/img/titleEP-07.png)

#### EP-08. Aplicación del descuento por transbordo

**Historia relacionada:** HU-08.

**Descripción textual:**

Un cliente realiza un viaje en la Línea 1 utilizando su bonobús virtual. El sistema registra la fecha y hora de validación y el pago correspondiente.

Cuarenta minutos después, el mismo cliente sube a un autobús de la Línea 2 y vuelve a utilizar su bonobús.

Al identificar que se trata de una línea diferente y que no ha transcurrido una hora desde la primera validación, el sistema reconoce el segundo viaje como transbordo y aplica el descuento correspondiente.

Se comprueba también que el descuento no se aplique cuando el segundo viaje se realiza en la misma línea o cuando han transcurrido 60 minutos o más.

**Resultado esperado:**

El segundo pago queda identificado como transbordo y se aplica el descuento cuando se cumplen las condiciones. En caso contrario, se utiliza la tarifa ordinaria.

![title EP-08](/img/titleEP-08.png)

#### EP-09. Solicitud de parada de bajada

**Historia relacionada:** HU-09.

**Descripción textual:**

Un pasajero se encuentra viajando en un autobús de la Línea 5 y tiene una validación activa asociada a dicho vehículo.

El autobús acaba de superar la Parada B y la siguiente parada de su recorrido es la Parada C.

El pasajero accede a la aplicación y solicita bajarse en la Parada C.

El sistema comprueba que el cliente tiene un viaje activo en ese autobús y que la parada solicitada es posterior a la última parada registrada.

Una vez verificados estos datos, la solicitud se comunica al conductor.

**Resultado esperado:**

El sistema acepta la solicitud e informa al conductor de que debe detenerse en la Parada C.

Si el cliente no tiene una validación activa en ese autobús, la aplicación rechaza la solicitud.

![title EP-09](/img/titleEP-09.png)

#### EP-10. Notificación de avería de un autobús

**Historia relacionada:** HU-10.

**Descripción textual:**

Un conductor está realizando un servicio en un autobús asignado a una línea determinada.

Durante el recorrido, el vehículo sufre una avería que le impide continuar. El conductor accede al sistema y selecciona la opción de notificar una avería crítica.

El sistema registra una incidencia vinculada al conductor, almacenando la fecha, la hora y el motivo de la avería.

A continuación, el autobús queda marcado como inactivo en su última parada registrada.

Las previsiones de llegada de ese vehículo desaparecen de las paradas posteriores y el contador de ocupación del sistema se actualiza a cero, según lo establecido en los requisitos.

**Resultado esperado:**

La incidencia queda registrada con estado inicial "Enviada" y asociada al conductor. El autobús cambia su estado a "Inactivo" y deja de aparecer como un vehículo disponible para continuar el recorrido.

El administrador puede consultar posteriormente la incidencia y actualizar su estado a "En proceso" o "Solucionada".

![title EP-10](/img/titleEP-10.png)

## 8. Matrices de trazabilidad

- Matriz de trazabilidad entre los elementos del modelo conceptual y los requisitos.

| Requisitos | Entidad(es) implicada(s) | Asociación(es) | Restricción(es) |
|:---|:---|:---|:---|
| **R.I.01** | `Usuario` | | `RN.14` |
| **R.I.02** | `Admin`, `Usuario`, `Conductor`, `Incidencia` | `contrata` (Admin-Conductor), `gestiona` (Admin-Incidencia) | `{Completa, disjunta}` (Usuarios) |
| **R.I.03** | `Conductor`, `Usuario`, `Bus` | `conduce` (Conductor-Bus) | `{Completa, disjunta}` (Usuarios) |
| **R.I.04** | `Cliente`, `Usuario`, `Bonobus` | `tiene` (Cliente-Bonobus) | `{Completa, disjunta}` (Usuarios) |
| **R.I.05** | `Incidencia`, `Conductor`, `Admin` | `notifica` (Conductor-Incidencia), `gestiona` (Admin-Incidencia) | `RN.15` |
| **R.I.06** | `Bus`, `Linea bus`, `Conductor` | `tiene` (Linea bus-Bus), `conduce` (Conductor-Bus) | `RN.04`, `RN.14`, `RN.17` |
| **R.I.07** | `Linea bus`, `Bus`, `Paradalinea`, `Parada` | `tiene` (Linea bus-Bus), `Paradalinea` (Linea bus-Parada) | `RN.14` |
| **R.I.08** | `Parada` | | `RN.14` |
| **R.I.09** | `Paradalinea`, `Linea bus`, `Parada` | `Paradalinea` (Linea bus-Parada) | `RN.14` |
| **R.I.10** | `ParadaBus`, `Bus`, `Paradalinea` | `ParadaBus` (Bus-Paradalinea) | `RN.17` |
| **R.I.11** | `Atencion cliente`, `Cliente`, `Admin` | `tiene` (Cliente-Atencion cliente), `gestiona` (Admin-Atencion cliente) | `RN.16` |
| **R.I.12** | `Viaje`, `Bus`, `Bonobus`, `Parada` | `realiza` (Bus-Viaje), `tiene` (Bonobus-Viaje) | `RN.07`, `RN.10`, `RN.13`, `RN.17` |
| **R.I.13** | `Pago`, `Viaje` | `hace` (Viaje-Pago) | `RN.06`, `RN.08`, `RN.13` |
| **R.I.14** | `Bonobus`, `Cliente` | `tiene` (Cliente-Bonobus), `tiene` (Bonobus-Viaje) | `RN.03`, `RN.12` |
| **R.I.15** | `Pago`, `MetodoPago` | | `RN.13` |
| **R.F.01** | `Bus`, `ParadaBus`, `Paradalinea`, `Parada` | `ParadaBus` (Bus-Paradalinea), `Paradalinea` (Linea bus-Parada) | |
| **R.F.02** | `Bus` | | `RN.04` |
| **R.F.03** | `Bus` | | `RN.02`, `RN.04` |
| **R.F.04** | `Bus`, `Viaje`, `Parada` | `realiza` (Bus-Viaje) |  |
| **R.F.05** | `Linea bus`, `Paradalinea`, `Parada` | `Paradalinea` (Linea bus-Parada) | `RN.14` |
| **R.F.06** | `Parada`, `Paradalinea`, `Linea bus` | `Paradalinea` (Linea bus-Parada) | `RN.14` |
| **R.F.07** | `Pago`, `Viaje`, `MetodoPago` | `hace` (Viaje-Pago) | `RN.06`, `RN.08`, `RN.13` |
| **R.F.08** | `Bonobus`, `Cliente`, `Viaje`, `Pago` | `tiene` (Cliente-Bonobus), `tiene` (Bonobus-Viaje), `hace` (Viaje-Pago) | `RN.01`, `RN.03`, `RN.12`, `RN.13` |
| **R.F.09** | `Viaje`, `Pago`, `Bonobus`, `Cliente` | `hace` (Viaje-Pago), `tiene` (Bonobus-Viaje), `tiene` (Cliente-Bonobus) | `RN.06`, `RN.07`, `RN.10` |
| **R.F.10** | `Incidencia`, `Bus`, `Linea bus`, `Conductor` | `tiene` (Bus-Incidencia), `tiene` (Linea bus-Bus), `notifica` (Conductor-Incidencia) | `RN.15` |
| **R.F.11** | `Bus`, `ParadaBus`, `Paradalinea` | `ParadaBus` (Bus-Paradalinea) | `RN.14` |
| **R.F.12** | `Bonobus` | | `RN.03`, `RN.11`, `RN.12` |
| **R.F.13** | `Cliente`, `Parada`, `Paradalinea`, `Linea bus` | `sube o baja` (Cliente-Parada), `Paradalinea` (Linea bus-Parada) | |
| **R.F.14** | `Paradalinea`, `Linea bus`, `Parada` | `Paradalinea` (Linea bus-Parada) | `RN.14` |
| **R.F.15** | `ParadaBus`, `Paradalinea`, `Linea bus` | `ParadaBus` (Bus-Paradalinea), `Paradalinea` (Linea bus-Parada) | `RN.17` |
| **R.F.16** | `Viaje`, `Bus`, `Parada` | `realiza` (Bus-Viaje) |  |
| **R.F.17** | `Incidencia`, `Conductor` | `notifica` (Conductor-Incidencia) | `RN.15` |
| **R.F.18** | `Incidencia`, `Bus` | `tiene` (Bus-Incidencia) | `RN.15` |
| **R.F.19** | `Parada`, `Paradalinea`, `ParadaBus`, `Bus`, `Linea bus` | `Paradalinea` (Linea bus-Parada), `ParadaBus` (Bus-Paradalinea), `tiene` (Linea bus-Bus) | `RN.02`, `RN.14` |
| **R.F.20** | `Bus`, `Linea bus`, `ParadaBus`, `Parada` | `tiene` (Linea bus-Bus), `ParadaBus` (Bus-Paradalinea) | `RN.02`, `RN.04` |
| **R.F.21** | `ParadaBus`, `Paradalinea`, `Linea bus`, `Parada` | `ParadaBus` (Bus-Paradalinea), `Paradalinea` (Linea bus-Parada) | `RN.14`, `RN.17` |
| **R.F.22** | `Viaje`, `Pago`, `Bus`, `Linea bus`, `Bonobus`, `Cliente` | `realiza` (Bus-Viaje), `tiene` (Linea bus-Bus), `hace` (Viaje-Pago), `tiene` (Bonobus-Viaje), `tiene` (Cliente-Bonobus) | `RN.06`, `RN.07`, `RN.10` |
| **R.F.23** | `Pago`, `Viaje`, `Bus`, `Linea bus`, `MetodoPago` | `hace` (Viaje-Pago), `realiza` (Bus-Viaje), `tiene` (Linea bus-Bus) | `RN.06`, `RN.08`, `RN.13` |
| **R.F.24** | `Bus`, `Linea bus`, `Incidencia` | `tiene` (Linea bus-Bus), `tiene` (Bus-Incidencia) | `RN.15`, `RN.17` |
| **R.F.25** | `Admin`, `Usuario`, `Atencion cliente`, `Incidencia` | `gestiona` (Admin-Atencion cliente), `gestiona` (Admin-Incidencia) | `RN.15`, `RN.16` |
| **R.F.26** | `Cliente`, `Usuario`, `Bonobus`, `Viaje`, `Pago` | `tiene` (Cliente-Bonobus), `tiene` (Bonobus-Viaje), `hace` (Viaje-Pago) | `RN.08`, `RN.12`, `RN.13` |
| **R.F.27** | `Cliente`, `Bonobus`, `Viaje`, `Bus`, `Linea bus` | `tiene` (Cliente-Bonobus), `tiene` (Bonobus-Viaje), `realiza` (Bus-Viaje), `tiene` (Linea bus-Bus) | `RN.13` |
| **R.F.28** | `Parada`, `Paradalinea`, `ParadaBus` | `Paradalinea` (Linea bus-Parada), `ParadaBus` (Bus-Paradalinea) | |
| **R.N.01** | `Bonobus`, `Viaje`, `Pago` | `tiene` (Bonobus-Viaje), `hace` (Viaje-Pago) | Regla de comportamiento (sin anotación) |
| **R.N.02** | `Bus` | | Regla de comportamiento (sin anotación) |
| **R.N.03** | `Bonobus` | | Anotación en `Bonobus` |
| **R.N.04** | `Bus` | | Anotación en `Bus` |
| **R.N.05** | `Bonobus`, `Viaje` | `tiene` (Bonobus-Viaje) | Regla de comportamiento (sin anotación) |
| **R.N.06** | `Viaje`, `Pago` | `hace` (Viaje-Pago) | Anotación en `Pago` |
| **R.N.07** | `Viaje` | | Anotación en `Viaje` |
| **R.N.08** | `Pago` | | Anotación en `Pago` |
| **R.N.09** | `Viaje`, `Bus`, `Parada` | `realiza` (Bus-Viaje) | Regla de comportamiento (sin anotación) |
| **R.N.10** | `Viaje`, `Bus`, `Linea bus` | `realiza` (Bus-Viaje), `tiene` (Linea bus-Bus) | Anotación en `Viaje` |
| **R.N.11** | `Bonobus` | | Regla de comportamiento (sin anotación) |
| **R.N.12** | `Bonobus` | | Anotación en `Bonobus` |
| **R.N.13** | `Pago`, `Viaje`, `Bonobus`, `MetodoPago` | `hace` (Viaje-Pago), `tiene` (Bonobus-Viaje) | Anotación en `Pago` |
| **R.N.14** | `Usuario`, `Bus`, `Linea bus`, `Parada`, `Paradalinea` | | Anotaciones en `Usuario`, `Bus`, `Linea bus`, `Parada` y `Paradalinea` |
| **R.N.15** | `Incidencia` | | Anotación en `Incidencia` |
| **R.N.16** | `Atencion cliente` | | Anotación en `Atencion cliente` |
| **R.N.17** | `Viaje`, `ParadaBus`, `Bus` | | Anotaciones en `Viaje`, `ParadaBus` y `Bus` |


-- fin entregable 2 --

## 89. Modelo relacional en 3FN

- Relaciones obtenidas al aplicar la transformación del modelo conceptual.

### 9.1.  Justificación de la estrategia de transformación de jerarquías

- si se identificaron jerarquías en el MC.


### 10. Matriz de trazabilidad MC/SQL (opcional):

- Restricciones sobre el MC / Elementos del modelo tecnológico (SQL) (Triggers, checks, etc.)
- Incluir Reglas de negocio — Constraints/Triggers en las matrices de trazabilidad para el entregable 3

|       | EntidadX   | AsociaciónX  | RestricciónX  | Entidad2 ...   | 
|:-------|:-------|:-------|:-------|:-------|
| TABLA-1 |        |        |        |        |
| TABLA-2 |        |        |        |        |
| TABLA-3 |        |        |        |        |
| TABLA-4 |        |        |        |        |
| TRIG-1 |        |        |        |        |
| TRIG-2 | X      | X      |        | X      |
| TRIG-3 |        | X      |        | X      |
| TRIG-4 |        |        | X      |        |
| CONST-1 |        |        |        |        |
| CONST-2 | X      | X      |        | X      |
| CONST-3 |        | X      |        | X      |
| CONST-4 |        |        | X      |        |

Se consideran todo tipo de constraints declarativas (aquellas definidas durante el CREATE TABLE).
-- fin entregable 3 --

## Referencias


