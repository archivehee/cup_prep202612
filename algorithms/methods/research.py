"""Starter method; replace generic guidance with state-aware retrieval."""
from algorithms.base import Guidance, PlanningAlgorithm

class Research(PlanningAlgorithm):
    requires_corpus = False
    def reset(self, initial, corpus):
        self.task_id = initial.task_id
    def get_guidance(self, state):
        return Guidance("Check current observations and available actions before selecting the next action.")

def create_algorithm(config):
    return Research()
