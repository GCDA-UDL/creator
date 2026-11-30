# ----------------------------------------------------------------------------------------------
# Llibre §2.9 — Pseudoinstruccions: mv és add amb x0 (compareu User i Loaded)
# Font: LlibreVersio4 · 2.9. Llenguatge assemblador i pseudoinstruccions · Exemple
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre2&example=l2_09
# ----------------------------------------------------------------------------------------------
.text
main:
# El que escriu el programador (Llegible i intuïtiu):
# Volem copiar el valor que hi ha a x11 directament dins del
# registre x10.

mv x10, x11

# El que genera realment l'assemblador per enviar al processador:
# Recordem que RISC-V no té cap instrucció física anomenada
# "mv".  L'assemblador sap que pot aconseguir el mateix resultat
# sumant zero al registre x0 gràcies a l'arquitectura del
# maquinari.

add x10, x11, x0
    li a7, 10
    ecall
