import sys; sys.path.insert(0,sys.argv[1]); import cut
sr,y,A0=cut.go('barricade',15.0,149.63,6,12.5,21); cut.save('barricade','o_barricade',sr,y,A0,-11.5); print('loop offset %.4f length %.3f'%(A0/sr,len(y)/sr))
