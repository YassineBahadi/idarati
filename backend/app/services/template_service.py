from sqlalchemy.orm import Session
from app.models.etape import Etape
from app.models.required_document import RequiredDocument
from typing import Dict, List, Optional


class TemplateService:
    """
    Service responsable de :

    - Génération des réponses IA finales
    - Injection des documents requis
    - Injection des étapes
    - Génération checklist frontend
    """

    def __init__(self, db: Session):
        self.db = db

    # =========================================================
    # DOCUMENTS
    # =========================================================
    def get_documents(self, demarche_id: int) -> List[RequiredDocument]:
        """
        Retourne les documents requis d'une démarche.
        """

        return (
            self.db.query(RequiredDocument)
            .filter(RequiredDocument.demarche_id == demarche_id)
            .order_by(RequiredDocument.ordre.asc())
            .all()
        )

    def get_documents_list(self, demarche_id: int) -> List[str]:
        """
        Retourne uniquement les noms des documents.
        """

        documents = self.get_documents(demarche_id)

        return [doc.nom for doc in documents]

    # =========================================================
    # ETAPES
    # =========================================================
    def get_etapes(self, demarche_id: int) -> List[Etape]:
        """
        Retourne les étapes d'une démarche.
        """

        return (
            self.db.query(Etape)
            .filter(Etape.demarche_id == demarche_id)
            .order_by(Etape.ordre.asc())
            .all()
        )

    def get_etapes_list(self, demarche_id: int) -> List[str]:
        """
        Retourne les étapes formatées.
        """

        etapes = self.get_etapes(demarche_id)

        return [
            f"{etape.ordre}. {etape.titre}"
            for etape in etapes
        ]

    # =========================================================
    # FORMAT DOCUMENTS
    # =========================================================
    def format_documents(self, documents: List[str]) -> str:
        """
        Formate les documents en texte darija propre.
        """

        if not documents:
            return "ما كاين حتى وثيقة مطلوبة"

        if len(documents) == 1:
            return documents[0]

        if len(documents) == 2:
            return f"{documents[0]} و {documents[1]}"

        return "، ".join(documents[:-1]) + f" و {documents[-1]}"

    # =========================================================
    # FORMAT ETAPES
    # =========================================================
    def format_etapes(self, etapes: List[str]) -> str:
        """
        Formate les étapes pour réponse IA.
        """

        if not etapes:
            return "ما كايناش خطوات"

        return "\n".join(etapes)

    # =========================================================
    # CHECKLIST FRONTEND
    # =========================================================
    def build_checklist(self, demarche_id: int) -> List[Dict]:
        """
        Génère checklist frontend.
        """

        documents = self.get_documents(demarche_id)

        checklist = []

        for index, document in enumerate(documents):

            checklist.append(
                {
                    "id": index + 1,
                    "nom": document.nom,
                    "checked": False,
                    "obligatoire": True
                }
            )

        return checklist

    # =========================================================
    # ETAPES FRONTEND
    # =========================================================
    def build_etapes_front(self, demarche_id: int) -> List[Dict]:
        """
        Génère les étapes détaillées pour frontend.
        """

        etapes = self.get_etapes(demarche_id)

        resultat = []

        for etape in etapes:

            resultat.append(
                {
                    "ordre": etape.ordre,
                    "titre": etape.titre,
                    "description": etape.description
                }
            )

        return resultat

    # =========================================================
    # CLEAN RESPONSE
    # =========================================================
    def clean_response(self, text: str) -> str:
        """
        Nettoyage texte final.
        """

        if not text:
            return ""

        # supprimer espaces multiples
        text = " ".join(text.split())

        # remettre sauts de ligne propres
        text = text.replace(" .", ".")
        text = text.replace(" ،", "،")

        return text.strip()

    # =========================================================
    # GENERATION COMPLETE
    # =========================================================
    def generer_reponse(
        self,
        template_brut: str,
        demarche_id: int,
        contexte: Optional[str] = None
    ) -> Dict:
        """
        Génère réponse finale complète.
        """

        # ============================================
        # Récupération données
        # ============================================

        documents = self.get_documents_list(demarche_id)

        etapes = self.get_etapes_list(demarche_id)

        # ============================================
        # Formatage
        # ============================================

        documents_texte = self.format_documents(documents)

        etapes_texte = self.format_etapes(etapes)

        # ============================================
        # Injection template
        # ============================================

        reponse = template_brut

        reponse = reponse.replace(
            "{documents}",
            documents_texte
        )

        reponse = reponse.replace(
            "{etapes}",
            etapes_texte
        )

        # ============================================
        # Nettoyage
        # ============================================

        reponse = self.clean_response(reponse)

        # ============================================
        # Frontend structures
        # ============================================

        checklist = self.build_checklist(demarche_id)

        etapes_detail = self.build_etapes_front(demarche_id)

        # ============================================
        # Final result
        # ============================================

        return {
            "success": True,

            "reponse": reponse,

            "documents": documents,

            "etapes": etapes,

            "checklist": checklist,

            "etapes_detail": etapes_detail,

            "demarche_id": demarche_id,

            "contexte": contexte
        }

    # =========================================================
    # FALLBACK RESPONSE
    # =========================================================
    def generer_reponse_simple(self, message: str = "") -> Dict:
        """
        Réponse fallback si IA ne comprend pas.
        """

        return {
            "success": False,

            "reponse": (
                "سمح ليا، ما فهمتش الطلب ديالك مزيان. "
                "واش تقدر تعاود بطريقة أخرى؟"
            ),

            "documents": [],

            "etapes": [],

            "checklist": [],

            "etapes_detail": [],

            "demarche_id": None,

            "contexte": None
        }