from fastapi import APIRouter, Depends

from app.database import SessionLocal
from app.models.user import User
from app.routers.auth import get_current_user
from app.services.suggestion_service import (
    city_suggestions,
    frequent_suggestions,
    get_user_suggestions,
    refresh_user_suggestions,
    suggestion_to_dict,
)


router = APIRouter(
    prefix="/suggestions",
    tags=["Suggestions"],
    dependencies=[Depends(get_current_user)],
)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


@router.get("")
def suggestions(
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    return [suggestion_to_dict(item) for item in get_user_suggestions(db, current_user)]


@router.get("/frequent")
def suggestions_frequent(
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    return frequent_suggestions(db, current_user)


@router.get("/by-city")
def suggestions_by_city(
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    return city_suggestions(db, current_user)


@router.post("/refresh")
def suggestions_refresh(
    current_user: User = Depends(get_current_user),
    db=Depends(get_db),
):
    return {
        "suggestions": [
            suggestion_to_dict(item)
            for item in refresh_user_suggestions(db, current_user)
        ]
    }
