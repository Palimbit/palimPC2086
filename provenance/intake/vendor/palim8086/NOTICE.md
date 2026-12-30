# Autoria y alcance de licencias

Copyright (c)2026 PC1512 FPGA contributors, conservado. Palimbit mantiene la
distribucion separada. LICENSE contiene MIT para el RTL original, bridges,
documentacion y utilidades originales que llevan ese SPDX. GPL2+ se conserva
para el banco/adaptadores que llevan esa cabecera, con texto completo en
LICENSES/GPL-2.0-or-later.txt. No se aplica una licencia MIT general al banco.

La procedencia historica original se conserva en verification/8086/PROVENANCE.md;
sus referencias a etapas/candidatos/rutas de PC1512 describen el origen, no una
dependencia funcional de este componente. verification/origin.json fija los
archivos exactos exportados y las adaptaciones de herramientas. Los nombres
PC1512 y comentarios antiguos de etapa no se reescriben en el RTL.

CoreMach2000735976cd1ec569be7fa00b05b71ca9c7e143 se uso como referencia8088
funcional; protocolo/adaptadores GPL2+ conservan atribucion. No se incluye
su C CPU ni microcodigo; su custodia exige preservar AndrewJenner, MiranGrca,
CoreMach/BluMach contributors, COPYING, AUTHORS y provenance/components.json
al preparar esa referencia externa. No equivale a una referencia de bus8086.

SingleStepTests/8086 e71c68d215a6bb8c356bd4cb3842de3bef345ca9, MIT Copyright2025
DanielBalsom, se fija mediante metadatos/hashes. EspecimenP80C86A-2 CMOS;
no se redistribuyen vectores en esta extraccion. Su licencia se conserva como
referencia. Las publicaciones Intel/Amstrad son referencias externas, no
documentos ni microcodigo redistribuidos. No BIOS, fuentes, discos o datos
propietarios. No origen SPK286. No afirmacion clean-room.

Verilator, Icarus, compilador, Make y Quartus son herramientas externas con
licencias propias. Ninguna se distribuye en este repositorio.

PC1640 area rewrites (2026): the optimized EU is retained with LF line endings from
PC1640 FPGA contributors, source revision and hashes in
verification/area-optimization-origin.json. Original CPU MIT authorship remains.
The intake CPU hash in verification/origin.json is historical; export_sha256
identifies this derived EU. No clean-room or new physical validation claim.

PC2086 local correction (2026-11-02): the EU checks its existing interrupt
boundary in BRANCH_FILL as well as DECODE, so taken-branch retirement is not
lost while waiting for the target prefetch. Original MIT authorship and the
pinned source revision remain; upstream byte snapshot is retained separately
as upstream/pc1512_8086_eu.sv.txt. See components.lock.json for hashes.
This is a local derivative, not a claim that the upstream component changed.

2026-11-03 PC2086 area derivative: one-hot control, explicit GPR channels,
bounded waitcounter and shared decimal/divider arithmetic. Original MIT
authorship, revisions and historical intake remain. Current hashes and exact
previous sources are recorded in components.lock.json and docs/multi-area-origin-20261103.json. No BIOS-specific shortcuts or firmware changes.
