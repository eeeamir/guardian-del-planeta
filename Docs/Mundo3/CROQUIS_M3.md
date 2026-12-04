# Mundo 3 — Croquis de los tres niveles

Vista desde arriba. El Guardián empieza en `z = 0` y avanza hacia el norte (`z` negativo). La calle mide 31 m de ancho (`x` de −15.5 a 15.5): calzada central de 10 m y aceras a los lados. Coordenadas en metros. Los edificios quedan fuera de los límites.

Leyenda: `N` nube (`n` ligera, `N` media, `ND` densa) · `E` emisor (+ terminal) · `RE` robot emisor · `RS` saboteador · `EF` estación de filtrado (gratis) · `DF` dispensador · `RC` rack de cartuchos · `PC` purificador de calle · `B` baliza · `O` oxígeno · `F` filtro suelto · `ED` EcoDato · `C` cápsula · `G` fuente del jefe · `T` torre · `S` salida

## 3-1 Ciudad entre humo (tutorial del purificador)

```
z      oeste (−x)                calle                 este (+x)
−102                              S
 −95   ED3        N(D3)                    ND(D2)        n(OP1, opcional)
 −86   E3 ■──T                    RE2 ↕                  F2
 −78                                              T──■ E2
 −74             N(D1)
 −68             O O O
 −66   EF2 / DF2                             B(P01)
 −61             C
 −56                       RE1 ↔
 −50   E1 ■──T                                           O
 −44   ED2
 −33   F1        ND(B1)                    N(B2)         O
 −24   EF1                                               DF1
 −15                                       O
 −12             N(A1)                                    ED1
  −6   O
   0                         inicio
```

Secuencia: Q → purificador · absorber A1 · 2 O → DF1 · plaza (sin filtro: EF1 gratis) · apagar E1 · RE1 · baliza · resto · salida.

## 3-2 Filtros bajo ataque (saboteadores, cartuchos y niebla)

```
z      oeste                      calle                 este
−110                              S
−106   AC                                              n(OP1)
−101   E3 ■──T     ND(D1)  ←radio 9 m→  PC3
 −94          N(D2)          RS3 (vuela)
 −86                                                   DF2 (saboteable)
 −84   RC2
 −81            O O O
       ┌──────────────── NIEBLA N1 (30 × 24 m) ────────────────┐
 −75   │                                N(C2)                  │
 −73   │                                          T──■ E2      │
 −71   │ F1                                                    │
 −66   │                      RE1 ↔                      ED3   │
 −60   │ E1 ■──T                                               │
 −58   │            N(C1)                                      │
       └───────────────────────────────────────────────────────┘
 −52   EF3     C                              B(P01)
 −46            ND(B2)
 −44                                                   EF2
 −42   PC2
 −38                                                   O
 −36                     RS2 (vuela)
 −34                           N(B1)
 −30                                                   PC1
 −27   RC1                                             ED2 (−25)
 −19            n(A1)        O
 −15   ED1                RS1 (vuela)
 −12                                                   DF1 (saboteable)
  −9   EF1
  −6            O
   0                         inicio
```

Rutas seguras: siempre hay una estación gratis (EF1, EF2, EF3) que no se puede sabotear, antes y después de la niebla. La baliza P01 queda en zona segura, antes de la niebla.

## 3-3 Señor Smog

```
z      oeste                                                   este
 −95  ═══════════════════ límite norte de la arena ═══════════════════
 −92   ED2                          S                              ED3
 −90                                                    O
 −86   O
 −84                               G3                              EF3
 −72   T(A) celeste                                          T(B) verde
 −66                    ( círculo de 9 m:  SEÑOR SMOG )
 −60   O                                                           O
 −52        G1                                            G2
 −44                               T(C) amarillo
 −42   EF2                                                        DF2
 −35  ════╗        ARENA 44 m de ancho (x −22 a 22)          ╔════
 −33      ║   ≈≈≈ MURO DE HUMO (se abre al despejar la calle) ≈≈≈  ║
 −28      ║  C(−3)                                  B(P01) (6.5)   ║
 −24      ║  DF1                                                    ║
 −20      ║        O                                       ED1      ║
 −18      ║                      n(A2)                              ║
 −16      ║  E1 ■──T                                                ║
 −10      ║           N(A1)                                         ║
  −8      ║                                              EF1        ║
  −5      ║                    O                                    ║
   0      ║                 inicio                                  ║
```

Fases: (1) 8 nubes pequeñas · (2) G1, G2 y G3: escudo con purificador + E en su consola · (3) torres A, B y C (30 % de filtro cada una) → núcleo, 6 purificaciones. Estaciones gratis EF2 y EF3 dentro de la arena.
