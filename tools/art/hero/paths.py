import os; HERE=os.path.dirname(os.path.abspath(__file__))+'/'; OUT=os.environ.get('HERO_OUT',HERE+'out/'); os.makedirs(OUT,exist_ok=True)
