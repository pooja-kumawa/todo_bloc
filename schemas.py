from pydantic import BaseModel
from typing import Optional

class TaskBase(BaseModel):
    title: str
    description: str = ""
    due_date: str          # "YYYY-MM-DD"
    status: str = "To-Do"  # "To-Do" | "In Progress" | "Done"
    blocked_by_id: Optional[int] = None

class TaskCreate(TaskBase):
    pass

class TaskUpdate(TaskBase):
    pass

class TaskResponse(TaskBase):
    id: int
    blocked_by_status: Optional[str] = None  # status of the blocker task

    class Config:
        from_attributes = True