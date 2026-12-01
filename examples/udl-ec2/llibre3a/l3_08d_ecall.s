# ----------------------------------------------------------------------------------------------
# Llibre §3.8 (d) — Entrada i sortida mitjançant ecall · addi, auipc, ecall [teclat]
# Font: LlibreVersio4 · 3.8. Entrada i sortida mitjançant ecall · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_08d
# ----------------------------------------------------------------------------------------------
.data

.align 2

# Reservem un espai net de 20 bytes (caràcters) inicialitzats a
# zero

buffer_text: .space 20

.text

main:
        # 1. Paràmetres per a la lectura

la a0, buffer_text      # 'a0': On volem que el simulador
# guardi el text
        li a1, 20               # 'a1': Mida màxima per no
# desbordar la memòria

        # 2. Crida de lectura síncrona (Servei 8: Read String)

li a7, 8
        ecall                   # L'usuari escriu el seu nom

# 3. Fem l'eco per pantalla de la memòria modificada
# (Servei 4: Print String)
        # L'adreça del búfer encara està a 'a0', així que podem
# canviar de servei directament

        li a7, 4
        ecall

        # 4. Aturem el procesador

        li a7, 10
        ecall
