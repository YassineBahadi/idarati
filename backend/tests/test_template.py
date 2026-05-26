import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.database import SessionLocal
from app.services.template_service import TemplateService
from app.services.intention_service import IntentionService

def test_template_generation():
    db = SessionLocal()
    intention_service = IntentionService(db)
    template_service = TemplateService(db)
    
    # Simuler une intention détectée
    phrase =     "بغيت نجدد الكارط الوطنية"

    intention = intention_service.analyser_intention(phrase)
    
    print(f"📝 Phrase: {phrase}")
    print(f"🎯 Intention détectée: {intention}")
    
    if intention['demarche_id'] and intention['contexte']:
        # Récupérer le template
        template_brut = intention_service.obtenir_template(
            intention['demarche_id'], 
            intention['contexte']
        )
        
        if template_brut:
            print(f"\n📋 Template brut: {template_brut}")
            
            # Générer la réponse complète
            reponse_complete = template_service.generer_reponse(
                template_brut,
                intention['demarche_id'],
                intention['contexte']
            )
            
            print(f"\n✅ RÉPONSE FINALE:\n{reponse_complete['reponse']}")
            print(f"\n📄 Documents: {reponse_complete['documents']}")
            print(f"\n📌 Étapes: {reponse_complete['etapes']}")
            print(f"\n✅ Checklist: {reponse_complete['checklist']}")
        else:
            print("❌ Aucun template trouvé")
    else:
        print("❌ Intention non reconnue")
        reponse = template_service.generer_reponse_simple(phrase)
        print(f"\n🔄 Réponse par défaut: {reponse['reponse']}")
    
    db.close()

if __name__ == "__main__":
    test_template_generation()