# r-lox

R-lox es un caso más de "Yet another implementation of lox" hecho en Ruby, basado en el libro Crafting Interpreters y las clases de lenguajes y compiladores de la facultad de Ingeniería de la Universidad de Buenos Aires.

## Debugger

El intérprete no agrega ninguna feature particular, tales como: programación orientada a objetos o alguna que otra azúcar sintáctica presente en algunos lenguajes de programación modernos que facilitan la programación. Sin embargo, para esta implementación de lox se construye un debugger basado en la interfaz de [gdb](https://sourceware.org/gdb/) con algunas de sus funcionalidades para permitir a los usuarios debuggear sus programas en lox.

### ¿Por qué un debugger?

De manera muy resumida, un intérprete de un lenguaje de programación está compuesto de:

- un scanner: el cual convierte el texto de los archivos a ejecutar en tokens y valida las reglas definidas del lenguaje
- un parser: que construye y valida los statements
- un intérprete: que toma los statements y los ejecuta en el lenguaje anfitrión

Por lo tanto, todo programa en tiempo de ejecución se puede pensar como una lista de instrucciones que va a ser ejecutada una a una, haciendo que el elemento interno "el intérprete" pueda ser pensado como un iterador.

```
┌─────────────┐      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ instruccion │ -->  │ instruccion │ --> │ instruccion │ --> │ instruccion │
└─────────────┘      └─────────────┘     └─────────────┘     └─────────────┘
                            ▲
                            │
                      [ interprete ]
```

Siguiendo esta idea, al agregar la posibilidad de que este programa permita la intervención del usuario mediante la entrada estándar, entonces se consigue la base necesaria para construir un debugger. Y a partir de allí, otras cosas como breakpoints, la posibilidad de visualizar el código que se está por ejecutar, ver las variables y sus valores, entre otras cosas, serían responsabilidad de esta nueva capa.


```
┌─────────────┐      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ instruccion │ -->  │ instruccion │ --> │ instruccion │ --> │ instruccion │
└─────────────┘      └─────────────┘     └─────────────┘     └─────────────┘
                            ▲
                            │

                      [ interprete ]

                            ▲
                            │

                       [ Debugger ]

                            ▲
                            │

                 [ Input del usuario ]
```

### Interfaz

El debugger de r-lox posee la siguiente interfaz y permite realizar las siguientes operaciones:

| Comando            | Abreviatura   | Argumento | Descripción                                                          |
| ------------------ | ------------- | --------- | -------------------------------------------------------------------- |
| `step`             | `s`           |           | Avanza al siguiente statement, entrando en las llamadas a funciones. |
| `next`             | `n`           |           | Avanza al siguiente statement, saltando las llamadas a funciones.    |
| `continue`         | `c`           |           | Ejecuta hasta que el programa termine o se alcance un breakpoint     |
| `break`            | `b`           | `<línea>` | Establece un breakpoint en el número de línea indicado.              |
| `delete`           | `d`           | `<línea>` | Elimina el breakpoint en el número de línea indicado.                |
| `info breakpoints` | `i b`         |           | Lista todos los breakpoints activos.                                 |
| `info locals`      | `il`          |           | Lista todas las variables locales del ámbito actual.                 |
| `list`             | `l`           |           | Muestra el código fuente alrededor de la línea actual.               |
| `backtrace`        | `bt`, `where` |           | Muestra la pila de llamadas actual.                                  |
| `quit`             | `q`           |           | Sale del depurador.                                                  |
| `help`             | `h`           |           | Muestra los comandos disponibles.                                    |

Para lo cual se necesita invocar la ejecución del programa con el flag de debugging:

    r-lox --debug <archivo>

### ¿Cómo está implementado? ¿Qué cambió sobre la implementación base?

El intérprete está implementado haciendo uso de una práctica polémica de la programación orientada a objetos que es heredar de una clase concreta. Por lo tanto, en particular en esta implementación, el debugger es una especialización del intérprete que agrega las funcionalidades anteriormente mencionadas.

Del mismo modo, la implementación base cambió muy poco: únicamente se agregó el registro del número de línea del cual proviene cada statement, para que el debugger pueda mostrar la línea y también se puedan configurar breakpoints más fácilmente.
