from sqlalchemy.orm import Session
from app.models.intention import Intention
from app.models.demarche import Demarche
from typing import Dict, Optional, Tuple

class IntentionService:
    """Service pour mapper le texte utilisateur vers une intention (démarche + contexte)"""
    
    def __init__(self, db: Session):
        self.db = db
    
    def analyser_intention(self, texte: str) -> Dict:
        """
        Analyse le texte utilisateur et retourne l'intention détectée.
        
        Args:
            texte: Texte transcrit (ex: "bghit njedded carte nationale")
            
        Returns:
            Dictionnaire avec:
            - demarche_id: ID de la démarche (ou None)
            - demarche_nom: Nom de la démarche (ou None)
            - contexte: 'renouvellement', 'perte', 'premiere_demande' (ou None)
            - confiance: score de confiance (0-1)
            - mots_identifies: liste des mots qui ont matché
        """
        texte_lower = texte.lower()
        
        # 1. Chercher les intentions par mot-clé
        intentions = self.db.query(Intention).all()
        
        actions_trouvees = []  # mots de type 'action' (njedded, bghit, etc.)
        objets_trouves = []    # mots de type 'objet' (carte nationale, passeport)
        etats_trouves = []     # mots de type 'etat' (tkhlet, tdef3et)
        
        for intention in intentions:
            if intention.mot_darija.lower() in texte_lower:
                if intention.type_mot == 'action':
                    actions_trouvees.append(intention)
                elif intention.type_mot == 'objet':
                    objets_trouves.append(intention)
                elif intention.type_mot == 'etat':
                    etats_trouves.append(intention)
        
        # 2. Déterminer la démarche (priorité aux objets explicites)
        demarche = None
        demarche_id = None
        demarche_nom = None
        
        if objets_trouves:
            # Prendre le premier objet trouvé
            intention_objet = objets_trouves[0]
            demarche_id = intention_objet.demarche_id
            if demarche_id:
                demarche = self.db.query(Demarche).filter(Demarche.id == demarche_id).first()
                if demarche:
                    demarche_nom = demarche.nom
        
        # 3. Déterminer le contexte (priorité aux états, puis actions)
        contexte = None
        
        if etats_trouves:
            # Un état (expirée, perdue) donne le contexte
            mot_etat = etats_trouves[0]
            if mot_etat.contexte:
                contexte = mot_etat.contexte
        elif actions_trouvees:
            # Une action (njedded) donne le contexte
            mot_action = actions_trouvees[0]
            if mot_action.contexte:
                contexte = mot_action.contexte
        
        # 4. Cas spéciaux : "bghit" seul indique "vouloir" mais pas de contexte précis
        # Par défaut, si action = renouvellement -> contexte = renouvellement
        
        # 5. Calculer la confiance
        confiance = 0
        if demarche_id:
            confiance += 0.5
        if contexte:
            confiance += 0.3
        if len(actions_trouvees) > 0 or len(objets_trouves) > 0:
            confiance += 0.2
        
        return {
            "demarche_id": demarche_id,
            "demarche_nom": demarche_nom,
            "contexte": contexte,
            "confiance": round(confiance, 2),
            "mots_identifies": {
                "actions": [i.mot_darija for i in actions_trouvees],
                "objets": [i.mot_darija for i in objets_trouves],
                "etats": [i.mot_darija for i in etats_trouves]
            }
        }
    
    def obtenir_template(self, demarche_id: int, contexte: str) -> Optional[str]:
        """Récupère le template de réponse correspondant"""
        from app.models.template_reponse import TemplateReponse
        
        template = self.db.query(TemplateReponse).filter(
            TemplateReponse.demarche_id == demarche_id,
            TemplateReponse.contexte == contexte
        ).first()
        
        if template:
            return template.texte_darija
        return None