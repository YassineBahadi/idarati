import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.database import SessionLocal
from app.services.intention_service import IntentionService

def test_mapping():
    db = SessionLocal()
    service = IntentionService(db)
    
    # Liste des phrases à tester
    test_phrases = [
    # RENOUVELLEMENT
    "بغيت نجدد الكارط الوطنية",
    "نجدد بطاقة التعريف الوطنية",
    
    # EXPIRATION
    "الكارط سلات",
    "بطاقة وطنية وفات",
    
    # CHANGEMENT
    "نبدل الكارط الوطنية",
    
    # PERTE
    "الكارط ضاعت ليا",
    "الكارط تودرات",
    
    # DESTRUCTION
    "الكارط تهرست",
    "الكارط تخسرات",
    
    # OBJETS SEULS (option test NLP)
    "carte nationale",
    "بطاقة وطنية",
    "la carte"
    ]
    
    for phrase in test_phrases:
        print(f"\n📝 Phrase: {phrase}")
        resultat = service.analyser_intention(phrase)
        print(f"   🎯 Démarche: {resultat['demarche_nom']} (ID: {resultat['demarche_id']})")
        print(f"   📌 Contexte: {resultat['contexte']}")
        print(f"   📊 Confiance: {resultat['confiance']}")
        print(f"   🔍 Mots: {resultat['mots_identifies']}")
        
        if resultat['demarche_id'] and resultat['contexte']:
            template = service.obtenir_template(resultat['demarche_id'], resultat['contexte'])
            print(f"   📋 Template: {template[:100]}..." if template else "   📋 Template: aucun")
    
    db.close()

if __name__ == "__main__":
    test_mapping()