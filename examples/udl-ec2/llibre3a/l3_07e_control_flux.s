# ----------------------------------------------------------------------------------------------
# Llibre §3.7 (e) — Control de flux i traducció d'estructures de programació · add, addi, auipc, beq, ecall, lw, slli
# Font: LlibreVersio4 · 3.7. Control de flux i traducció d’estructures de programació · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, ecall, lw, slli
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_07e
# ----------------------------------------------------------------------------------------------
.data

.align 2
vector: .word 5, 10, 15        # 3 elements de 32 bits (4 bytes cadascun)

.text
main:

        la s0, vector             # Punter a l'adreça base del vector
        li t0, 0                  # Índex logic (0, 1, 2)
        li t1, 3                  # Límit d'elements
        li t2, 0                  # Acumulador per a la suma

bucle_memoria:
        beq t0, t1, fi_memoria     # Si hem arribat a 3 elements,
# acabem

        # L'adreça efectiva per a paraules requereix multiplicar
# l'índex per 4
# (El desplaçament lògic 0, 1, 2 s'ha de convertir en
# offsets 0, 4, 8)

slli t3, t0, 2            # t3 = índex * 4 (fent servir
# desplaçament de bits)
        add t4, s0, t3            # Adreça efectiva = Base (s0) +
# Offset (t3)

        # Càrrega i avaluació

lw t5, 0(t4)              # Llegim l'element del vector des
# de la memòria
        add t2, t2, t5            # Sumem l'element al nostre
# acumulador general

        # Avancem a la següent iteració

addi t0, t0, 1            # Incrementem índex
        j bucle_memoria

fi_memoria:
        # Quan acabi, el registre t2 contindrà el valor 30 (5 + 10
# + 15)

        # L'execució continua amb normalitat des d'aquí
    li a7, 10
    ecall
