# protocol-core-consumidor

Consumidor de referencia de [`protocol-core`](https://github.com/alexisromtz-lab/protocol-core).
No clona el motor, no lo instala y no importa su paquete: lo **usa** como acción, que es
exactamente lo que va a hacer un tercero.

La pregunta que responde este repositorio no es «¿funciona el álgebra?» —eso está probado en
410 pruebas del motor— sino «¿puede un repositorio distinto del dueño componer una cadena de
custodia con tres renglones de YAML, sin secretos y sin permisos extra?». Hasta que este
workflow no corrió, esa frase era una afirmación; ahora es una medición.

## Los tres renglones

```yaml
- uses: alexisromtz-lab/protocol-core@v0.3.0
  with:
    recibos: recibos/R1.json,recibos/R2.json
```

## Cuatro trabajos, cuatro mediciones

| trabajo | qué mide | resultado esperado |
|---|---|---|
| `compone` | la cadena real `A → B → C` | `rc=0`, veredicto `intacta` |
| `frontera-rota` | un `B → C` internamente válido que leyó otro estado de `B`, con `fallar: false` | `rc=1`, veredicto `frontera_rota` |
| `rojo-por-default` | el default `fallar: true` | el paso falla solo: `outcome=failure` |
| `recibo-compuesto` | `salida:` — el recibo de extremo a extremo que se archiva | un JSON canónico de 2 tramos, `A → C`, subido como artefacto |

El segundo caso es el que importa comercialmente: el recibo roto **no** es basura sintáctica.
Se generó pidiéndole al motor el digest recalculado de un `B` distinto y publicándolo, que es lo
que haría un productor honesto que midió otro estado. El recibo es válido; lo roto es la
frontera. La puerta lo nombra —`frontera | rota | el tramo anterior dejo 1cf813700b96 y el
siguiente leyo 3a47025f7cfe`— en vez de reventar o de devolver vacío.

## El límite, dicho por el propio motor

Componer compone bytes: no autentica autoría ni decide si el nodo intermedio hizo su trabajo. El
motor imprime esas dos líneas `limite` en **cada** corrida, también en la verde. Quien necesita
más corre su verificador externo.

## Lo que este repositorio no mide

Nada de aquí acredita adopción: un consumidor de referencia prueba que la superficie **existe y
es usable**, no que alguien la vaya a usar. Eso se mide en descargas del release y en issues.

Publicado desde `protocol-core` v0.3.0, con `SHA256SUMS.txt` en
[el release](https://github.com/alexisromtz-lab/protocol-core/releases/tag/v0.3.0).
