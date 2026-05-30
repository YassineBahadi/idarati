"""
Mapping aligné avec les données PostgreSQL
"""

# =====================================================================
# MOTS CLÉS
# =====================================================================

KEYWORDS = {
    # ================================================================
    # ACTIONS
    # ================================================================
    "بغيت نجدد": ("action", "renouvellement"),
    "نجدد": ("action", "renouvellement"),
    "نعاودها": ("action", "renouvellement"),

    "نبدل": ("action", "changement"),

    # ================================================================
    # ÉTATS
    # ================================================================
    "سلات": ("etat", "expiree"),
    "وفات": ("etat", "expiree"),

    "ضاعت ليا": ("etat", "perdue"),
    "تودرات": ("etat", "perdue"),

    "تهرست": ("etat", "detruite"),
    "تخسرات": ("etat", "detruite"),

    # ================================================================
    # OBJETS
    # ================================================================
    "بطاقة وطنية": ("objet", "cin"),
    "بطاقة التعريف الوطنية": ("objet", "cin"),
    "الكارط الوطنية": ("objet", "cin"),
    "لاكارط": ("objet", "cin"),
    "cin": ("objet", "cin"),
}

# =====================================================================
# OBJET -> DEMARCHE
# =====================================================================

OBJET_TO_DEMARCHE = {
    "cin": 1,  # adapter si l'ID réel est différent
}

# =====================================================================
# NOMS DES DÉMARCHES
# =====================================================================

DEMARCHE_NAMES = {
    "cin": "Carte d'Identité Nationale"
}

# =====================================================================
# TEMPLATES
# =====================================================================

CONTEXTE_TO_TEMPLATE = {
    "renouvellement":
        "وخا أسي/ألالة. باش تجدد البطاقة الوطنية ديالك، غايخصوك هاد الوثائق: {documents}. وها هما الخطوات اللي خاصك تتبع: {etapes}",

    "perdue":
        "تودرات ليك البطاقة الوطنية؟ أول حاجة خاصك ديرها هي تمشي عند البوليس دير التبليغ على الضياع. من بعد، غاتوجد هاد الوثائق: {documents}",

    "expiree":
        "البطاقة الوطنية ديالك سالات الصلاحية ديالها. خاصك تدير طلب التجديد.",

    "detruite":
        "البطاقة الوطنية ديالك تهرسات أو تخسرات. خاصك تدير طلب جديد وتعوضها.",

    "changement":
        "إلى بغيتي تبدل المعلومات ديال البطاقة الوطنية، خاصك تجمع الوثائق المطلوبة وتدفع الطلب.",

    "premiere_demande":
        "على السلامة! يلا كنتي غاتصاوب البطاقة الوطنية لأول مرة، ها هما الوثائق اللي خاصك تجمع: {documents}",
}

# =====================================================================
# DÉTECTION
# =====================================================================

def detect_intention(texte: str) -> dict:
    """
    Détection simple basée sur les mots-clés de la base.
    """

    texte = texte.strip()

    detected_objet = None
    detected_contexte = None

    # Recherche des expressions les plus longues d'abord
    sorted_keywords = sorted(
        KEYWORDS.items(),
        key=lambda x: len(x[0]),
        reverse=True
    )

    for expression, (type_val, valeur) in sorted_keywords:

        if expression in texte:

            if type_val == "objet":
                detected_objet = valeur

            elif type_val == "action":
                detected_contexte = valeur

            elif type_val == "etat":
                detected_contexte = valeur

    # Détermination de la démarche
    demarche_id = None
    demarche_nom = None

    if detected_objet:

        demarche_id = OBJET_TO_DEMARCHE.get(detected_objet)

        demarche_nom = DEMARCHE_NAMES.get(
            detected_objet,
            detected_objet
        )

    # Calcul confiance
    confiance = 0.0

    if detected_objet:
        confiance += 0.6

    if detected_contexte:
        confiance += 0.4

    return {
        "demarche_id": demarche_id,
        "demarche_nom": demarche_nom,
        "contexte": detected_contexte,
        "confiance": min(confiance, 1.0),
        "texte_original": texte,
    }