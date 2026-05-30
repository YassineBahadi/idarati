from app.utils.darija_mapping import detect_intention
from app.utils.llm_fallback import ask_gemini, ask_ollama


class IntentionService:
    """
    Service d'analyse d'intention hybride :
    1. Mapping Darija (rapide, fiable)
    2. LLM fallback (Gemini / Ollama)
    """

    def __init__(self, db):
        self.db = db

    # =========================
    # 1. ANALYSE PRINCIPALE
    # =========================
    def analyser_intention(self, texte: str) -> dict:
        """
        Méthode utilisée par ia.py (IMPORTANT)
        → Wrapper vers analyse hybride
        """
        return self.analyser_intention_hybride(texte)

    # =========================
    # 2. HYBRIDE (CORE LOGIC)
    # =========================
    def analyser_intention_hybride(self, texte: str) -> dict:
        """
        Analyse hybride :
        - mapping darija
        - fallback LLM si confiance faible
        """

        # 1. Nettoyage sécurité
        if not texte:
            return {
                "demarche_id": None,
                "demarche_nom": None,
                "contexte": None,
                "confiance": 0.0,
                "texte_original": ""
            }

        # 2. Analyse par mapping local (ULTRA RAPIDE)
        result = detect_intention(texte)

        # 3. Fallback LLM si incertain
        if result.get("confiance", 0) < 0.5:

            llm_response = ask_gemini(texte)

            if not llm_response:
                llm_response = ask_ollama(texte)

            if llm_response:
                # On enrichit la réponse sans casser le format
                result["llm_response"] = llm_response

                # boost de confiance (car validation externe)
                result["confiance"] = max(result.get("confiance", 0), 0.7)

                # tentative simple d'extraction intelligente
                extracted = self._extract_intent_from_llm(llm_response)

                if extracted:
                    result.update(extracted)

        return result

    # =========================
    # 3. EXTRACTION SIMPLE LLM
    # =========================
    def _extract_intent_from_llm(self, text: str) -> dict:
        """
        Essaye d'extraire une intention structurée depuis le LLM
        sans dépendre d'un JSON strict (robuste pour démo)
        """

        text = text.lower()

        demarche_id = None
        contexte = None
        demarche_nom = None

        # CIN
        if "carte" in text or "cin" in text:
            demarche_id = 1
            demarche_nom = "Carte Nationale d'Identité"

        # permis
        elif "permis" in text:
            demarche_id = 2
            demarche_nom = "Permis de Conduire"

        # passeport
        elif "passeport" in text:
            demarche_id = 3
            demarche_nom = "Passeport"

        # contexte
        if "renouvel" in text:
            contexte = "renouvellement"
        elif "perdu" in text:
            contexte = "perdue"
        elif "vol" in text:
            contexte = "volee"
        elif "expire" in text:
            contexte = "expiree"

        if demarche_id or contexte:
            return {
                "demarche_id": demarche_id,
                "demarche_nom": demarche_nom,
                "contexte": contexte,
            }

        return {}

    # =========================
    # 4. TEMPLATE (COMPAT IA.PY)
    # =========================
    def obtenir_template(self, demarche_id: int, contexte: str):
        """
        Version placeholder compatible avec ia.py
        (tu peux brancher DB ensuite)
        """

        # version safe démo
        templates = {
            (1, "renouvellement"): "باش تجدد البطاقة الوطنية خاصك: CIN + photo + formulaire",
            (1, "perdue"): "إلا ضيعات البطاقة، خاصك déclaration perte ف commissariat",
            (2, "renouvellement"): "باش تجدد رخصة السياقة: visite médicale + dossier",
            (3, "perdue"): "باش تعاود دير passeport: déclaration perte + dossier",
        }

        return templates.get((demarche_id, contexte))

    # =========================
    # 5. FALLBACK SIMPLE
    # =========================
    def generer_reponse_simple(self, question: str):
        """
        Réponse de secours si rien n'est détecté
        """

        return {
            "reponse": "سمح ليا، ما فهمتش الطلب ديالك. واش ممكن تعاود؟",
            "documents": [],
            "etapes": [],
            "checklist": [],
            "etapes_detail": [],
            "demarche_id": None,
            "contexte": None,
            "confiance": 0.0
        }