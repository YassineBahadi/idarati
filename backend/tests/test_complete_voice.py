import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import requests

BASE_URL = "http://localhost:8015"

def test_voice():
    """Test complet de l'IA (aligné avec la base CIN)"""
    
    # 1. Santé
    print("\n1. Test santé...")
    r = requests.get(f"{BASE_URL}/ia/health")
    print(f"   Santé: {r.json()}")

    # 2. Test intention (ALIGNÉ DB)
    print("\n2. Test intention...")

    test_phrases = [
        # =========================
        # RENOUVELLEMENT
        # =========================
        "بغيت نجدد البطاقة الوطنية",
        "نجدد بطاقة وطنية",
        "نعاودها الكارط الوطنية",

        # =========================
        # CHANGEMENT
        # =========================
        "نبدل بطاقة التعريف الوطنية",

        # =========================
        # EXPIRATION
        # =========================
        "الكارط الوطنية سلات",
        "بطاقة وطنية وفات",

        # =========================
        # PERTE
        # =========================
        "الكارط ضاعت ليا",
        "الكارط تودرات",

        # =========================
        # DESTRUCTION
        # =========================
        "لاكارط تهرست",
        "بطاقة وطنية تخسرات",
    ]
    
    for phrase in test_phrases:
        r = requests.post(f"{BASE_URL}/ia/test", json={"texte": phrase})
        
        try:
            print(f"\n   '{phrase}'")
            print(f"   -> {r.json()}")
        except Exception:
            print(f"   Erreur parsing response: {r.text}")

    # 3. Chat test
    print("\n3. Test chat...")

    r = requests.post(
        f"{BASE_URL}/ia/chat",
        json={"question": "بغيت نجدد البطاقة الوطنية"}
    )

    if r.status_code == 200:
        data = r.json()
        print(f"   Réponse: {data.get('reponse', '')[:120]}...")
    else:
        print(f"   Erreur: {r.status_code} - {r.text}")


if __name__ == "__main__":
    test_voice()