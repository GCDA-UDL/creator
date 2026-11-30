# ----------------------------------------------------------------------------------------------
# Llibre §2.11 — Convenció de crides: pròleg i epíleg d'una subrutina (context: a0 = 3, a1 = 4 → imprimeix 12)
# Font: LlibreVersio4 · 2.11. Convenció de crides i ABI · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, jalr, lw, sw
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre2&example=l2_11
# ----------------------------------------------------------------------------------------------
.text
main:
    li a0, 3            # context UdL: arguments
    li a1, 4
    jal ra, calcul_complex
    li a7, 1            # imprimeix el resultat (12)
    ecall
    li a7, 10
    ecall

calcul_complex:
# 1. Reservem espai a la pila. Necessitem guardar 2
# registres (8 bytes), però la norma de l'ABI ens obliga a
# alinear a 16 bytes. Restem 16.

    addi sp, sp, -16

        # 2. Desem a la pila els registres que estem obligats a
# preservar

    sw ra, 12(sp)      # Protegim l'adreça de retorn
    sw s0, 8(sp)           # Protegim s0 perquè el farem servir a
# dins

         # Ara podem utilitzar s0 lliurement sense trencar el codi
# dels altres

    add s0, a0, a1         # Sumem els arguments d'entrada
    addi a0, s0, 5         # Posem el resultat al registre a0
# (retorn de resultats)

# 3. Restaurem els valors originals des de la pila cap als # registres

    lw s0, 8(sp)
    lw ra, 12(sp)

        # 4. Alliberem l'espai de la pila sumant els mateixos 16
# bytes

    addi sp, sp, 16

        # 5. Retornem al programa principal. El registre 'ra'
# torna a tenir el valor correcte.

    jr ra
