# ----------------------------------------------------------------------------------------------
# Llibre §3.4 (b) — Operacions amb registres i immediats · add, addi, ecall, slli, sub
# Font: LlibreVersio4 · 3.4. Operacions amb registres i immediats · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, slli, sub
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_04b
# ----------------------------------------------------------------------------------------------
.text
main:
        # Inicialitzem les variables d'entrada (A=5, B=3, C=10)
        li t0, 5    # A
       li t1, 3    # B
        li t2, 10   # C

       # 1. Suma: (A + B)
        add t3, t0, t1          # t3 ara val 8

        # 2. Multiplicació per 4 mitjançant desplaçament a
# l'esquerra (22)

        slli t3, t3, 2          # t3 esdevé 32 (8 * 4)

        # 3. Resta final: (A + B) * 4 - C

sub t4, t3, t2        # t4 emmagatzema el resultat final
# (32 - 10 = 22)
    li a7, 10
    ecall
