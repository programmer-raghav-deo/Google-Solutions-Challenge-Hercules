from flask import Flask, request, jsonify
from inference import get_hybrid_score

app = Flask(__name__)

@app.route("/predict", methods=["POST"])
def predict():
    data = request.get_json()
    
    # 1. Extract the 'need' and the 'volunteers' list
    need = data.get("need")
    volunteers = data.get("volunteers") # Expecting the list here
    
    if not need or not volunteers:
        return jsonify({"error": "Missing need or volunteers list"}), 400

    # 2. Get the raw scores
    scores = get_hybrid_score(need_text=need, volunteer_data=volunteers)
    
    # 3. Map scores back to volunteers
    results = []
    for i in range(len(volunteers)):
        # Create a copy of the volunteer dict so we don't modify the input data
        v_result = volunteers[i].copy()
        v_result["match_score"] = round(scores[i], 4) # Add the score
        results.append(v_result)
    
    # 4. Sort results: Highest score first
    results.sort(key=lambda x: x["match_score"], reverse=True)
    
    return jsonify({
        "need": need,
        "matches": results
    })

if __name__ == "__main__":
    app.run(debug=True)