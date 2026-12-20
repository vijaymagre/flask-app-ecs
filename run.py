import os

from app import app

app.run(
    host='0.0.0.0',
    port=int(os.environ.get('PORT', 80)),
    debug=os.environ.get('FLASK_DEBUG') == '1',
)
