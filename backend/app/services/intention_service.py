from sqlalchemy.orm import Session
from app.models.intention import Intention
from app.models.demarche import Demarche
from app.models.template_reponse import TemplateReponse
from typing import Dict, Optional
import re
from difflib import SequenceMatcher


class IntentionService:
    """Service robuste pour Whisper + Darija + matching flou"""

    def __init__(self, db: Session):
        self.db = db

    # =========================
    # NORMALISATION (IMPORTANT)
    # =========================
    def normalize(self, text: str) -> str:
        """
        Normalise texte arabe/darija pour améliorer le matching
        """
        text = text.lower().strip()

        # enlever ponctuation
        text = re.sub(r"[^\w\s\u0600-\u06FF]", " ", text)

        # normalisation lettres arabes fréquentes
        replacements = {
            "ة": "ه",
            "ى": "ي",
            "ؤ": "و",
            "ئ": "ي",
            "إ": "ا",
            "أ": "ا",
            "آ": "ا",
        }

        for k, v in replacements.items():
            text = text.replace(k, v)

        # enlever espaces multiples
        text = re.sub(r"\s+", " ", text)

        return text


    # =========================
    # FUZZY MATCH
    # =========================
    def fuzzy_match(self, a: str, b: str, threshold: float = 0.75) -> bool:
        return SequenceMatcher(None, a, b).ratio() >= threshold


    # =========================
    # MAIN LOGIC
    # =========================
    def analyser_intention(self, texte: str) -> Dict:

        texte_norm = self.normalize(texte)

        intentions = self.db.query(Intention).all()

        actions = []
        objets = []
        etats = []

        matched_words = {
            "actions": [],
            "objets": [],
            "etats": []
        }

        # =========================
        # MATCHING INTELLIGENT
        # =========================
        for i in intentions:
            mot_norm = self.normalize(i.mot_darija)

            # exact OR fuzzy match
            if mot_norm in texte_norm or self.fuzzy_match(mot_norm, texte_norm):

                if i.type_mot == "action":
                    actions.append(i)
                    matched_words["actions"].append(i.mot_darija)

                elif i.type_mot == "objet":
                    objets.append(i)
                    matched_words["objets"].append(i.mot_darija)

                elif i.type_mot == "etat":
                    etats.append(i)
                    matched_words["etats"].append(i.mot_darija)

        # =========================
        # DEMARCHE
        # =========================
        demarche_id = None
        demarche_nom = None

        if objets:
            obj = objets[0]
            demarche_id = obj.demarche_id

            if demarche_id:
                demarche = self.db.query(Demarche).filter(Demarche.id == demarche_id).first()
                if demarche:
                    demarche_nom = demarche.nom

        # =========================
        # CONTEXTE
        # =========================
        contexte = None

        if etats:
            contexte = etats[0].contexte

        elif actions:
            contexte = actions[0].contexte

        # fallback intelligent
        if not contexte and "جدد" in texte_norm:
            contexte = "renouvellement"

        if not contexte and "ضايع" in texte_norm:
            contexte = "perte"

        # =========================
        # CONFIDENCE SCORE
        # =========================
        confiance = 0

        if demarche_id:
            confiance += 0.5

        if contexte:
            confiance += 0.3

        if actions or objets or etats:
            confiance += 0.2

        return {
            "texte_normalise": texte_norm,
            "demarche_id": demarche_id,
            "demarche_nom": demarche_nom,
            "contexte": contexte,
            "confiance": round(confiance, 2),
            "mots_identifies": matched_words
        }


    # =========================
    # TEMPLATE
    # =========================
    def obtenir_template(self, demarche_id: int, contexte: str) -> Optional[str]:

        template = self.db.query(TemplateReponse).filter(
            TemplateReponse.demarche_id == demarche_id,
            TemplateReponse.contexte == contexte
        ).first()

        return template.texte_darija if template else None