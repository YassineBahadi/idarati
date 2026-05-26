from sqlalchemy.orm import Session
from app.models.intention import Intention
from app.models.demarche import Demarche
from app.models.template_reponse import TemplateReponse
from typing import Dict, Optional


class IntentionService:
    """Service de détection d'intention (Darija + FR + mix)"""

    def __init__(self, db: Session):
        self.db = db

    def analyser_intention(self, texte: str) -> Dict:
        """
        Analyse texte utilisateur → intention structurée
        """

        if not texte:
            return self._empty_result()

        texte_lower = texte.lower()

        intentions = self.db.query(Intention).all()

        actions_trouvees = []
        objets_trouves = []
        etats_trouves = []

        # =========================
        # MATCHING ROBUSTE
        # =========================
        for intention in intentions:
            mot = (intention.mot_darija or "").lower()

            if not mot:
                continue

            # match simple substring
            if mot in texte_lower:
                if intention.type_mot == "action":
                    actions_trouvees.append(intention)
                elif intention.type_mot == "objet":
                    objets_trouves.append(intention)
                elif intention.type_mot == "etat":
                    etats_trouves.append(intention)

        # =========================
        # DEMARCHE
        # =========================
        demarche_id = None
        demarche_nom = None

        if objets_trouves:
            obj = objets_trouves[0]
            demarche_id = obj.demarche_id

            if demarche_id:
                demarche = self.db.query(Demarche).filter(
                    Demarche.id == demarche_id
                ).first()

                if demarche:
                    demarche_nom = demarche.nom

        # =========================
        # CONTEXTE
        # =========================
        contexte = None

        if etats_trouves:
            contexte = etats_trouves[0].contexte

        elif actions_trouvees:   # ✅ FIX IMPORTANT
            contexte = actions_trouvees[0].contexte

        # =========================
        # CONFIDENCE SCORE
        # =========================
        confiance = 0.0

        if demarche_id:
            confiance += 0.5
        if contexte:
            confiance += 0.3
        if actions_trouvees or objets_trouves:
            confiance += 0.2

        return {
            "demarche_id": demarche_id,
            "demarche_nom": demarche_nom,
            "contexte": contexte,
            "confiance": round(confiance, 2),
            "mots_identifies": {
                "actions": [i.mot_darija for i in actions_trouvees],
                "objets": [i.mot_darija for i in objets_trouves],
                "etats": [i.mot_darija for i in etats_trouves],
            }
        }

    def obtenir_template(self, demarche_id: int, contexte: str) -> Optional[str]:
        """Récupérer template final"""

        if not demarche_id or not contexte:
            return None

        template = self.db.query(TemplateReponse).filter(
            TemplateReponse.demarche_id == demarche_id,
            TemplateReponse.contexte == contexte
        ).first()

        return template.texte_darija if template else None

    def _empty_result(self):
        return {
            "demarche_id": None,
            "demarche_nom": None,
            "contexte": None,
            "confiance": 0.0,
            "mots_identifies": {
                "actions": [],
                "objets": [],
                "etats": []
            }
        }