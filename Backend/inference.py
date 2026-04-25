import numpy as np
from sklearn.metrics.pairwise import cosine_similarity
from sentence_transformers import SentenceTransformer

weights={'context': 0.5, 'skill': 0.3, 'rating': 0.2}

model = SentenceTransformer("volunteer_model_v1")

def get_hybrid_score(need_text, volunteer_data):
    # 1. Encode the Need
    need_emb = model.encode([need_text])
    
    # 2. Extract Volunteer Data
    past_projects = [v['past_project'] for v in volunteer_data]
    current_skills = [v['skill'] for v in volunteer_data]
    ratings = np.array([v['rating'] for v in volunteer_data]) / 5.0 # Normalize 1-5 scale to 0-1
    
    # 3. Get Semantic Similarities
    project_embs = model.encode(past_projects)
    skill_embs = model.encode(current_skills)
    
    context_scores = cosine_similarity(need_emb, project_embs)[0]
    skill_scores = cosine_similarity(need_emb, skill_embs)[0]
    
    # 4. Calculate Weighted Final Score
    final_scores = (weights['context'] * context_scores) + \
                   (weights['skill'] * skill_scores) + \
                   (weights['rating'] * ratings)
    
    return final_scores.tolist()