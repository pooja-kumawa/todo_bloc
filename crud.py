from sqlalchemy.orm import Session
from models import Task
from schemas import TaskCreate, TaskUpdate

def get_all_tasks(db: Session):
    tasks = db.query(Task).all()
    result = []
    for task in tasks:
        blocker_status = None
        if task.blocked_by_id:
            blocker = db.query(Task).filter(Task.id == task.blocked_by_id).first()
            if blocker:
                blocker_status = blocker.status
        t = task.__dict__.copy()
        t["blocked_by_status"] = blocker_status
        result.append(t)
    return result

def get_task(db: Session, task_id: int):
    return db.query(Task).filter(Task.id == task_id).first()

def create_task(db: Session, task: TaskCreate):
    db_task = Task(**task.model_dump())
    db.add(db_task)
    db.commit()
    db.refresh(db_task)
    return db_task

def update_task(db: Session, task_id: int, task: TaskUpdate):
    db_task = db.query(Task).filter(Task.id == task_id).first()
    if not db_task:
        return None
    for key, value in task.model_dump().items():
        setattr(db_task, key, value)
    db.commit()
    db.refresh(db_task)
    return db_task

def delete_task(db: Session, task_id: int):
    db_task = db.query(Task).filter(Task.id == task_id).first()
    if db_task:
        # Remove blocked_by references to this task
        db.query(Task).filter(Task.blocked_by_id == task_id).update(
            {"blocked_by_id": None}
        )
        db.delete(db_task)
        db.commit()
    return db_task