# Mundo 2, nivel 2: suelo, incendiarias y núcleo

- Las mallas de suelo y sendero se excluyen de la transparencia de cámara. Se mantienen las colisiones y el desvanecimiento de árboles y obstáculos altos.
- Las dos máquinas incendiarias tienen escala funcional 1.65 (modelo, caja física y altura de lanzamiento ajustados). No cambian el intervalo de 3.2 s, aviso de 1.2 s, daño, alcance ni generación de focos por fuego.
- El núcleo N01 usa una variante propia (`nucleo_generador`), independiente del jefe del nivel 3. No exige derrotar antes a las otras máquinas.
- Cuando el jugador se aproxima a 13 m, el núcleo genera hasta dos bichitos voladores simultáneos. Primera aparición tras 2 s de proximidad, reposición cada 4 s. Se reutilizan modelo, animaciones y ataque en picada del Ala-Sucia; tienen dos impactos de vida. El primer impacto de agua sobre el núcleo detiene nuevas apariciones; al tercero el núcleo se destruye, los bichitos restantes desaparecen y se liberan tres residuos metálicos.
- Los bichitos no generan XP, residuos ni objetivos de restauración. El denominador inicial es 26 (12 objetivos forestales, 11 metales, 3 EcoDatos), más los incendios dinámicos. Checkpoints `incendios_v2` migran el núcleo ya completado a su nuevo estado final; `incendios_v3` conserva impactos parciales. Los bichitos son amenazas temporales y no se guardan individualmente.
- Se amplió la suite QA del Mundo 2 con verificaciones de suelo, escala, generación, límite, bloqueo por agua y restauración. Las pruebas requieren ejecutar Godot; no fueron ejecutadas en el entorno de edición.
