# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 4 — Problema introductori 4 · addi, auipc, ecall [teclat]
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p4
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 4: Interfície interactiva mitjançant serveis del
# sistema
# ==============================================================

.data

avis_entrada: .asciz "Introdueix el teu nom d'usuari: "
avis_sortida: .asciz "\nAccés concedit. Benvingut, "

.align 2

buffer_usuari: .space 32        # Zona de memòria reservada per
# l'entrada (32 bytes)

.text

.globl main

main:
        # Petició a l'usuari (Print String)

la a0, avis_entrada        # Pas de l'adreça del missatge a a0
        li a7, 4                  # Codi de servei 4 per imprimir
        ecall

        # Lectura síncrona i segura del teclat (Read String)

la a0, buffer_usuari       # a0 indica al sistema on desar les
# dades capturades
        li a1, 32                 # a1 limita la captura per evitar
# desbordaments
        li a7, 8                  # Codi de servei 8 per lectura de
# cadena
        ecall                 # El simulador bloqueja l'execució
# fins a rebre l'enter

        # Impressió del prefix de resposta

la a0, avis_sortida
        li a7, 4
        ecall

        # Impressió de les dades emmagatzemades al búfer
        la a0, buffer_usuari      # Apuntem a les dades que l'usuari
# acaba d'introduir
        li a7, 4
        ecall

        li a7, 10
        ecall
