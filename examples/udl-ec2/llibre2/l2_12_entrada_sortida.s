# ----------------------------------------------------------------------------------------------
# Llibre §2.12 — Entrada i sortida: ecall 1 imprimeix un enter
# Font: LlibreVersio4 · 2.12. Entrada i sortida · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre2&example=l2_12
# ----------------------------------------------------------------------------------------------
.text
main:
# 1. Preparem la dada d'entrada

li a0, 42     # Carreguem el valor a imprimir al registre a0.
# L'entorn buscarà la informació en aquest calaix
# concret.

# 2. Definim el servei d'entrada/sortida

li a7, 1    # El codi funcional 1 indica l'ordre "Imprimir un
# enter". Segons la convenció, l'hem de situar
# obligatòriament a a7.

# 3. Executem la crida

ecall       # El processador fa una pausa, cedeix el control a
# l'emulador, s'imprimeix el '42' a la consola, i el
# sistema ens retorna el control per continuar
# treballant a la línia següent.
    li a7, 10
    ecall
