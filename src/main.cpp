#include <ofMain.h>
#include "ofApp.h"

#ifdef TARGET_LINUX
#include <GLFW/glfw3.h>
#endif

//========================================================================
int main( ){

    ofGLFWWindowSettings settings;
    settings.numSamples = 4;
    settings.decorated = true;
    //ofGLWindowSettings settings;
    settings.setSize(1280, 960);
    settings.setGLVersion(3, 2);
    settings.windowMode = OF_WINDOW;
    settings.title = "ACorEx";

    auto window = ofCreateWindow(settings);
    auto app = make_shared<ofApp>();

    //TODO.70
#ifdef TARGET_LINUX
    ofPixels icon;
    if ( ofLoadImage(icon, "icon.png") ) // bin/data/icon.png
    {
        //icon.setImageType ( OF_IMAGE_COLOR_ALPHA );
        auto glfwWindow = std::dynamic_pointer_cast<ofAppGLFWWindow>(window);
        if ( glfwWindow )
        {
            glfwWindow->setWindowIcon ( icon );
        }
    }
#endif
    
    ofRunApp ( window, app );
    ofRunMainLoop();
}
