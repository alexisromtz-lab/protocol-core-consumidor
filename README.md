# protocol-core-consumidor

Consumidor de referencia de [`protocol-core`](https://github.com/alexisromtz-lab/protocol-core).
No clona el motor, no lo instala y no importa su paquete: lo **usa** como acción, que es
exactamente lo que va a hacer un tercero.

La pregunta que responde este repositorio no es «¿funciona el álgebra?» —eso está probado en
427 pruebas del motor— sino «¿puede un repositorio distinto del dueño componer una cadena de
custodia con tres renglones de YAML, sin secretos y sin permisos extra?». Hasta que este
workflow no corrió, esa frase era una afirmación; ahora es una medición.

## Los tres renglones

```yaml
- uses: alexisromtz-lab/protocol-core@v0.3.1
  with:
    recibos: recibos/R1.json,recibos/R2.json
```

## Ocho trabajos, ocho mediciones

| trabajo | qué mide | resultado esperado |
|---|---|---|
| `compone` | la cadena real `A → B → C` | `rc=0`, veredicto `intacta` |
| `frontera-rota` | un `B → C` internamente válido que leyó otro estado de `B`, con `fallar: false` | `rc=1`, veredicto `frontera_rota` |
| `rojo-por-default` | el default `fallar: true` | el paso falla solo: `outcome=failure` |
| `recibo-compuesto` | `salida:` — el recibo de extremo a extremo que se archiva | un JSON canónico de 2 tramos, `A → C`, subido como artefacto |
| `compuesto-firmado` | la firma del emisor junto al compuesto, con `exigir-firma: "true"` | `rc=0`, `intacta`, `firmado=true` |
| `firma-alterada` | la misma firma con un carácter cambiado | `rc=1`, la cadena sigue `intacta`, `firmado=false` |
| `pareja-incompleta` | firma sin clave pública | `rc=2`, `firmado=false` |
| `capsula` | `bash demo.sh`: emite la carpeta con el comando publicado y la verifica con `env -i`, sin red y sin el paquete instalado | `-> cierra`, ocho piezas subidas como artefacto |

El segundo caso es el que importa comercialmente: el recibo roto **no** es basura sintáctica.
Se generó pidiéndole al motor el digest recalculado de un `B` distinto y publicándolo, que es lo
que haría un productor honesto que midió otro estado. El recibo es válido; lo roto es la
frontera. La puerta lo nombra —`frontera | rota | el tramo anterior dejo 1cf813700b96 y el
siguiente leyo 3a47025f7cfe`— en vez de reventar o de devolver vacío.

## La prueba de un renglón

```bash
git clone -q https://github.com/alexisromtz-lab/protocol-core-consumidor && cd protocol-core-consumidor && bash demo.sh
```

Necesita `uvx` y `python3`; no necesita credenciales ni acceso a nada privado. Emite la carpeta de
verificación del compuesto firmado que vive en `recibos/` y la comprueba con `env -i`, sin red y sin
el paquete instalado, y termina en `-> cierra`. Un carácter cambiado en cualquier archivo de
`capsula/` la pone en `REFUTA` con `rc=1`. Es el mismo guion que corre el trabajo `capsula`.

## El límite, dicho por el propio motor

Componer compone bytes: no autentica autoría ni decide si el nodo intermedio hizo su trabajo. El
motor imprime esas dos líneas `limite` en **cada** corrida, también en la verde. Quien necesita
más corre su verificador externo.

## La firma la coteja, no la produce

La acción **no firma**: firmar exige la semilla privada y este paso corre en el CI de
quien compra, sin secretos. La puerta coteja la firma Ed25519 que el emisor dejó al lado
del compuesto —`compuesto-firmado.firma` y `.pub`, 129 y 65 bytes— contra los bytes
canónicos del recibo. Un recibo que se firmara a sí mismo se autorizaría solo.

La semilla con la que se firmó el artefacto de demostración se generó, se usó y se
borró; no está en este repositorio ni en su historia. No hace falta para verificar:
cotejar sólo pide la clave pública. El cuarto trabajo comprueba además que el compuesto
guardado es **byte a byte** el que el motor reemite (`cmp`), porque la firma cubre esos
bytes y no el archivo tal como quedó en el disco.

## Lo que este repositorio no mide

Nada de aquí acredita adopción: un consumidor de referencia prueba que la superficie **existe y
es usable**, no que alguien la vaya a usar. Eso se mide en descargas del release y en issues.

Publicado desde `protocol-core` v0.3.2, con `SHA256SUMS.txt` en
[el release](https://github.com/alexisromtz-lab/protocol-core/releases/tag/v0.3.2).
