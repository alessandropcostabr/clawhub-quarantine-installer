#!/bin/bash

SKILL_NAME=$1
QUARANTINE_DIR="/home/alessandro/clawd/skills-quarantine"
AUDIT_SCRIPT="/home/alessandro/clawd/scripts/clawhub-quarantine.sh"
CLAWHUB_BIN="npx clawhub"

if [ -z "$SKILL_NAME" ]; then
  echo "Uso: $0 <nome-da-skill>"
  exit 1
fi

echo "Iniciando instalação da skill '$SKILL_NAME' em quarentena..."
$CLAWHUB_BIN install "$SKILL_NAME" --dir "$QUARANTINE_DIR" --force

if [ $? -eq 0 ]; then
  echo "Skill '$SKILL_NAME' instalada com sucesso em quarentena."
  echo "Executando script de auditoria..."
  if [ -f "$AUDIT_SCRIPT" ]; then
    bash "$AUDIT_SCRIPT" audit "$SKILL_NAME"
    if [ $? -eq 0 ]; then
      echo "Auditoria da skill '$SKILL_NAME' concluída."
      echo "Por favor, revise manualmente a skill em '$QUARANTINE_DIR/$SKILL_NAME' e o relatório em '/home/alessandro/clawd/reports/quarantine'."
      echo "Após a revisão, você pode promover a skill para produção manualmente para ~/.openclaw/workspace/skills."
    else
      echo "Erro na execução do script de auditoria para '$SKILL_NAME'."
    fi
  else
    echo "Aviso: Script de auditoria '$AUDIT_SCRIPT' não encontrado. Pulando auditoria."
  fi
else
  echo "Erro: Falha na instalação da skill '$SKILL_NAME' em quarentena."
fi
