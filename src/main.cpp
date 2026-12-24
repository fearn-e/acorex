#include <ofMain.h>
#include "ofApp.h"

//========================================================================
int main( ){

    //TODO.68
    //ofGLFWWindowSettings settings;
    //settings.numSamples = 4;
    //settings.decorated = false;

    ofGLWindowSettings settings;
    settings.setSize(1280, 960);
    settings.setGLVersion(3, 2);
    settings.windowMode = OF_WINDOW;
    settings.title = "ACorEx";

    auto window = ofCreateWindow(settings);
    auto app = make_shared<ofApp>();

    ofRunApp(window, app);
    ofRunMainLoop();
}
