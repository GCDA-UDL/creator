# ----------------------------------------------------------------------------------------------
# Llibre §3.8 (b) — Entrada i sortida mitjançant ecall · addi, ecall [teclat]
# Font: LlibreVersio4 · 3.8. Entrada i sortida mitjançant ecall · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_08b
# ----------------------------------------------------------------------------------------------
.text

main:
        # 1. Esperem que l'usuari teclegi un número (Servei 5:
# Read Int)

li a7, 5
        ecall        # L'execució es bloqueja. En acabar, 'a0'
# conté el nombre.

        # 2. Imprimim el número que acabem de rebre (Servei 1:
# Print Int)
        # L'avantatge de l'ABI és que el resultat de la lectura ja
# està dipositat exactament al registre 'a0', que és el
# mateix que necessita la impressió.

li a7, 1
        ecall

        # 3. Sortida neta

li a7, 10
        ecall
