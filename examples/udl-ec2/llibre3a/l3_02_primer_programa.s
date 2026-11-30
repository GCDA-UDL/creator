# ----------------------------------------------------------------------------------------------
# Llibre §3.2 — El primer programa
# Font: LlibreVersio4 · 3.2. El primer programa · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_02
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES (Directives i Etiquetes)
# ==========================================

.data

# Reservem una paraula de 32 bits i hi desem el valor 2026.
# L'etiqueta 'any_actual' ens permetrà trobar aquesta adreça més
# tard.

any_actual: .word 2026

# Reservem espai per a una cadena de caràcters.
# La directiva .asciz hi afegeix el byte nul (0x00) al final de
# forma invisible.

missatge: .asciz "Iniciant el sistema...\n"

# ==========================================
# 2. SEGMENT DE CODI (Instruccions i Lògica)
# ==========================================

.text

# Aquesta etiqueta marca el punt d'entrada principal de
# l'algorisme

main:

        # Bloc d'impressió
        # Utilitzem pseudoinstruccions (la, li) per preparar els
# registres.
    la a0, missatge     # Carreguem l'adreça del text a
# l'argument a0
    li a7, 4               # Indiquem el servei 4 (Imprimir cadena)
# a a7
    ecall                  # Cridem al simulador perquè executi
# l'acció

        # Bloc de càrrega de dades
        # Llegim la variable numèrica des de la memòria externa
# cap a l'interior (t1)

    la t0, any_actual      # Busquem on està la variable utilitzant
# la seva etiqueta
    lw t1, 0(t0)           # Instrucció base (Load Word) per llegir
# la dada 2026

        # Bloc de finalització
        # Sempre hem d'indicar al maquinari quan ha acabat la seva
# feina.

    li a7, 10              # Servei 10 (Exit)
    ecall                  # Aturem el processador de forma segura
