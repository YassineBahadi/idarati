import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import requests
import json

BASE_URL = "http://localhost:8015"

def test_chat():
    """Teste l'endpoint /ia/chat avec différentes phrases"""
    
    print("\n" + "="*60)
    print("🧪 TEST DE L'ENDPOINT /ia/chat")
    print("="*60)
    
    test_cases = [
    # RENOUVELLEMENT
    {"question": "بغيت نجدد البطاقة الوطنية", "attendu": "renouvellement"},
    {"question": "نجدد بطاقة وطنية", "attendu": "renouvellement"},
    {"question": "نعاودها الكارط الوطنية", "attendu": "renouvellement"},

    # CHANGEMENT
    {"question": "نبدل بطاقة التعريف الوطنية", "attendu": "changement"},

    # EXPIRATION
    {"question": "الكارط الوطنية سلات", "attendu": "expiree"},
    {"question": "بطاقة وطنية وفات", "attendu": "expiree"},

    # PERTE
    {"question": "الكارط ضاعت ليا", "attendu": "perdue"},
    {"question": "الكارط تودرات", "attendu": "perdue"},

    # DESTRUCTION
    {"question": "لاكارط تهرست", "attendu": "detruite"},
    {"question": "بطاقة وطنية تخسرات", "attendu": "detruite"},

    # NON RECONNU
    {"question": "السلام عليكم", "attendu": "non reconnu"},
    {"question": "شنو ندير", "attendu": "non reconnu"},

    # PAS DANS TA DB (passeport)
    {"question": "بغيت passeport", "attendu": "non reconnu (pas encore implémenté)"},
    ]
    
    for test in test_cases:
        print(f"\n📝 Question: {test['question']}")
        print(f"   Attendu: {test['attendu']}")
        
        response = requests.post(
            f"{BASE_URL}/ia/chat",
            json={"question": test['question']}
        )
        
        if response.status_code == 200:
            data = response.json()
            print(f"   ✅ Réponse: {data['reponse'][:100]}...")
            print(f"   📊 Confiance: {data.get('confiance', 0)}")
            print(f"   📋 Contexte détecté: {data.get('contexte', 'N/A')}")
        else:
            print(f"   ❌ Erreur: {response.status_code} - {response.text}")

def test_health():
    """Teste l'état de santé du service IA"""
    print("\n" + "="*60)
    print("🏥 TEST DE SANTÉ")
    print("="*60)
    
    response = requests.get(f"{BASE_URL}/ia/health")
    if response.status_code == 200:
        print(f"✅ Service IA OK: {response.json()}")
    else:
        print(f"❌ Service IA HS: {response.status_code}")

def test_demarches():
    """Teste la liste des démarches disponibles"""
    print("\n" + "="*60)
    print("📋 LISTE DES DÉMARCHES DISPONIBLES")
    print("="*60)
    
    response = requests.get(f"{BASE_URL}/ia/demarches")
    if response.status_code == 200:
        demarches = response.json()
        for d in demarches:
            print(f"   - {d['id']}: {d['nom']}")
    else:
        print(f"❌ Erreur: {response.status_code}")

if __name__ == "__main__":
    test_health()
    test_demarches()
    test_chat()
    
    print("\n" + "="*60)
    print("✨ TESTS TERMINÉS")
    print("="*60)