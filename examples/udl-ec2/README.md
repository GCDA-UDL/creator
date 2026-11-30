# Exemples «UdL · EC2» per a CREATOR

Programes del material de l'assignatura **Estructura de Computadors 2** (Universitat de Lleida, curs 2026) com a conjunts
d'exemples de CREATOR per a l'arquitectura RISC-V (RV32IMFD): llibre *Arquitectura i programació en llenguatge assemblador
RISC-V* (v4), Sessions de pràctiques 1–4, Pràctica 2 (Joc del Penjat) i diapositives de teoria (CREATOR-V2).

**Autors:** Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026.

| id | Conjunt | Programes | Contingut |
|---|---|---|---|
| `udl-ec2-s1` | UdL · EC2 · Sessió 1 (registres) | 6 | Sessió de pràctiques 1: introducció a CREATOR i conceptes generals de RISC-V |
| `udl-ec2-s2` | UdL · EC2 · Sessió 2 (memòria i E/S) | 11 | Sessió de pràctiques 2: gestió de variables en memòria RAM i entrada/sortida |
| `udl-ec2-s3` | UdL · EC2 · Sessió 3 (control de flux) | 12 | Sessió de pràctiques 3: control de flux i aritmètica de punters |
| `udl-ec2-s4` | UdL · EC2 · Sessió 4 (subrutines i pila) | 9 | Sessió de pràctiques 4: conveni de crida i gestió de la pila |
| `udl-ec2-penjat` | UdL · EC2 · Pràctica 2 (Joc del Penjat) | 3 | Pràctica 2: annexos del projecte Joc del Penjat (seqüències ANSI, programa documentat) |
| `udl-ec2-llibre2` | UdL · EC2 · Llibre cap. 2 (arquitectura) | 5 | Llibre «Arquitectura i programació en assemblador RISC-V», capítol 2 |
| `udl-ec2-llibre3a` | UdL · EC2 · Llibre cap. 3 (§3.2–3.8) | 20 | Llibre, capítol 3: primer programa, registres, memòria, control de flux i E/S |
| `udl-ec2-llibre3b` | UdL · EC2 · Llibre cap. 3 (§3.9–3.13) | 17 | Llibre, capítol 3: subrutines, pila, bones pràctiques, problemes i Tres en Ratlla |
| `udl-ec2-teoria` | UdL · EC2 · Teoria (CREATOR-V2) | 17 | Diapositives de teoria CREATOR-V2: exemples executables |

Els conjunts de les Sessions, la Pràctica 2 i la Teoria surten al menú dins l'apartat «EC2 · En revisió (professorat)» (camp
`group` de `examples/example_set.json`), pendents de l'avaluació del professorat de l'assignatura.

Com s'usen: pestanya Editor › **Examples** › desplegable del conjunt › programa. Enllaç directe:
`?architecture=RISC-V (RV32IMFD)&example_set=<id del conjunt>&example=<id del programa>` (ids als `list.json`).

Notes:
- Cada fitxer porta una capçalera amb la font (document, secció), els mnemònics i, si cal, el context afegit.
- Els fragments didàctics del llibre i de les diapositives s'han envoltat amb `.text` / `main:` / sortida (`ecall 10`) i,
  quan són subrutines soles, amb un `main` que les crida (línies marcades «context UdL»).
- Quatre erratas del material s'han corregit aquí (E3 llibre §3.6, E4 llibre §3.10, E5 diapositiva 11, E6 diapositiva 19);
  la capçalera del fitxer ho indica.
- Dos programes són errors intencionats del llibre (§3.3 `lw` no alineat, §3.10 recursió infinita) i la diapositiva 37
  té la versió errònia de `max` per al Sentinel: la capçalera i la descripció ho avisen.
- No s'inclouen: la solució de referència del Penjat (`penjat.assx`, només professorat), els exemples del capítol 4 que
  necessiten la placa CREATino, i els fragments del llibre que no tenen prou context per executar-se (§1–2: `lw`
  sense dades, `bucle_suma`, `sw 0(sp)` sense reserva, `jal` sense sortida, `blt … continuar`; §3.6 `ocupada`;
  diapositives 6, 10, 13, 20, 21, 30, 33, 36). Pendents d'un mini-programa de context.
- Generats amb `build_examples_udl_ec2.py` (repositori del PID EPS_9, carpeta `CREATOR/_tutorial_ec2/`) a partir dels blocs
  extrets dels `.docx`/`.pptx` i executats al motor de CREATOR; validats amb `check_examples_udl_ec2.py`.
